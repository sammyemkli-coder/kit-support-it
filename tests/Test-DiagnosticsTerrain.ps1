#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$scripts = Join-Path (Split-Path $PSScriptRoot) 'scripts'
$script:count = 0
function Check([bool]$condition,[string]$label) {
    if (-not $condition) { throw "Échec : $label" }
    $script:count++; "OK : $label"
}
$fixtures = @{}
function Get-NetAdapter { [CmdletBinding()]param() [pscustomobject]@{Name='Port [A]';ifIndex=12;Status='Up'} }
$fixtures.dhcp = [pscustomobject]@{InterfaceIndex=12; DHCPEnabled=$true; IPAddress=@('169.254.1.2','fe80::1'); DHCPServer='192.0.2.1'; DHCPLeaseObtained=(Get-Date).AddHours(-2); DHCPLeaseExpires=(Get-Date).AddHours(-1)}
$fixtures.pc = [pscustomobject]@{Domain='ad.example.test';PartOfDomain=$true;DomainRole=1}
function Get-CimInstance {
    [CmdletBinding()]param($ClassName,$OperationTimeoutSec)
    switch ($ClassName) {
        Win32_ComputerSystem { $fixtures.pc }
        Win32_NetworkAdapterConfiguration { $fixtures.dhcp }
        Win32_TCPIPPrinterPort { $fixtures.portsWin32 }
        default { throw "Classe non attendue : $ClassName" }
    }
}
$fixtures.adCalls=0
function Test-ComputerSecureChannel { [CmdletBinding()]param() $fixtures.adCalls++; $true }
$fixtures.ports = @([pscustomobject]@{Name='IP_[LAB]';PrinterHostAddress='192.0.2.40';PortNumber=9100;Protocol=1;SNMPEnabled=$true})
function Get-Printer { [CmdletBinding()]param() [pscustomobject]@{Name='File [LAB]';PortName='IP_[LAB]';DriverName='Pilote test'} }
function Get-PrinterPort { [CmdletBinding()]param() $fixtures.ports }
function Get-SmbClientConfiguration { [CmdletBinding()]param() [pscustomobject]@{RequireSecuritySignature=$true;EnableInsecureGuestLogons=$false} }
function Get-SmbConnection { [CmdletBinding()]param()
    [pscustomobject]@{ServerName='nas.example.test';ShareName='commun';Dialect='3.1.1';Encrypted=$true;Credential='NON_AFFICHER';UserName='NON_AFFICHER'}
    [pscustomobject]@{ServerName='autre.example.test';ShareName='commun';Dialect='3.0';Encrypted=$false}
}
$fixtures.fixtureLogs = 0
function Get-WinEvent { [CmdletBinding(DefaultParameterSetName='Query')]param([Parameter(ParameterSetName='Info')]$ListLog,[Parameter(ParameterSetName='Query')]$FilterHashtable,$MaxEvents)
    if ($ListLog) { [pscustomobject]@{IsEnabled=$ListLog -notlike '*Admin'}; return }
    $fixtures.fixtureLogs++
    if (-not $FilterHashtable.StartTime -or $MaxEvents -ne 10 -or $FilterHashtable.LogName -notlike '*DHCP*') { throw 'Filtre inattendu' }
    [pscustomobject]@{TimeCreated=Get-Date;Id=1;ProviderName='DHCP';Level=2;Message='NON_AFFICHER'}
}
$dhcpTool = Join-Path $scripts 'reseau/Get-BailDHCPv4.ps1'
$d = & $dhcpTool -Interface 'Port [A]'
Check ($d.Etat -eq 'LinkLocal' -and $d.IPv4.Count -eq 1) 'DHCP : APIPA prioritaire sur un ancien bail'
$fixtures.dhcp.IPAddress=@('192.0.2.7'); $fixtures.dhcp.DHCPLeaseExpires=(Get-Date).AddHours(1)
Check ((& $dhcpTool -Interface 'Port [A]').Etat -eq 'BailDeclareActif') 'DHCP : bail annoncé par le client'
$fixtures.dhcp.DHCPEnabled=$false
Check ((& $dhcpTool -Interface 'Port [A]').Etat -eq 'DHCPDesactive') 'DHCP : interface statique'
$printTool = Join-Path $scripts 'impression/Get-PortFileImpression.ps1'
$p = & $printTool -File 'File [LAB]'
Check ($p.Destination -eq '192.0.2.40' -and $p.Protocole -eq 'RAW' -and $p.PortTCP -eq 9100) 'Impression : jointure exacte, pas de joker'
$fixtures.portsWin32 = @([pscustomobject]@{Name='IP_[LAB]'; HostAddress='192.0.2.50'; PortNumber=515; Protocol=2; SNMPEnabled=$false})
$p = & $printTool -File 'File [LAB]'
Check ($p.Destination -eq '192.0.2.50' -and $p.Protocole -eq 'LPR' -and $p.PortTCP -eq 515 -and $p.SNMPConfigure -eq $false) 'Impression : propriétés du port TCP/IP standard'
$fixtures.ports = @(); $fixtures.portsWin32 = @()
Check ((& $printTool -File 'File [LAB]').Etat -eq 'PortNonExpose') 'Impression : file distante ou port non exposé'
$smbTool = Join-Path $scripts 'partages/Get-EtatClientSMB.ps1'
$s = & $smbTool -Serveur 'nas.example.test'
Check ($s.SignatureExigee -and $s.Connexions.Count -eq 1 -and $s.Connexions[0].Dialecte -eq '3.1.1') 'SMB : politique et négociation séparées'
Check (($s | ConvertTo-Json -Depth 4) -notmatch 'NON_AFFICHER') 'SMB : pas de nom utilisateur ni de credential dans la sortie'
$adTool = Join-Path $scripts 'identite/Test-CanalAD.ps1'
Check ((& $adTool).Etat -eq 'OK' -and $fixtures.adCalls -eq 1) 'AD : membre éligible, test sans réparation'
$fixtures.pc.DomainRole=5
Check ((& $adTool).Etat -eq 'NonApplicable' -and $fixtures.adCalls -eq 1) 'AD : aucun test Netlogon sur un DC'
$fixtures.pc.PartOfDomain=$false
Check ((& $adTool).Etat -eq 'NonApplicable' -and $fixtures.adCalls -eq 1) 'AD : aucun test Netlogon hors domaine'
$events = @(& (Join-Path $scripts 'poste/Get-ChronologieSupport.ps1') -Scenario DHCP -Minutes 15 -MaxParJournal 10)
Check ($events.Count -eq 2 -and $fixtures.fixtureLogs -eq 1 -and 'Desactive' -in $events.Etat) 'Journaux : canal désactivé distingué, fenêtre et plafond vérifiés'
Check (($events | ConvertTo-Json) -notmatch 'NON_AFFICHER') 'Journaux : ni message ni données brutes'
"$script:count vérifications terrain simulées."
