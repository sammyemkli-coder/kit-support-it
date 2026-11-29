#Requires -Version 5.1
<#
.SYNOPSIS
Associe le bail IPv4 déclaré, l’interface et le lien. Ne libère ni ne renouvelle le bail.
#>
[CmdletBinding()]
param([ValidateLength(1,256)][string]$Interface)
$interfaces = @(Get-NetAdapter -ErrorAction Stop | Where-Object { -not $Interface -or $_.Name -eq $Interface })
if ($Interface -and $interfaces.Count -ne 1) { throw 'Interface locale exacte introuvable ou ambiguë.' }
$configs = @(Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -OperationTimeoutSec 8 -ErrorAction Stop)
$maintenant = Get-Date
foreach ($nic in $interfaces) {
    $cfg = $configs | Where-Object InterfaceIndex -eq $nic.ifIndex | Select-Object -First 1
    $ipv4 = @(foreach ($adresse in $cfg.IPAddress) {
        $ip = $null
        if ([ipaddress]::TryParse($adresse,[ref]$ip) -and $ip.AddressFamily -eq 'InterNetwork') { $ip.IPAddressToString }
    })
    $etat = if ($null -eq $cfg -or $null -eq $cfg.DHCPEnabled) { 'NonExpose' }
    elseif (-not $cfg.DHCPEnabled) { 'DHCPDesactive' }
    elseif (@($ipv4 | Where-Object { $_ -notlike '169.254.*' }).Count -eq 0 -and $ipv4.Count -gt 0) { 'LinkLocal' }
    elseif ($ipv4.Count -gt 0 -and $cfg.DHCPServer -and $cfg.DHCPLeaseExpires -gt $maintenant) { 'BailDeclareActif' }
    else { 'BailNonConfirme' }
    [pscustomobject]@{Interface=$nic.Name;Index=$nic.ifIndex;Lien=$nic.Status;IPv4=$ipv4;DHCP=$cfg.DHCPEnabled;Serveur=$cfg.DHCPServer;Debut=$cfg.DHCPLeaseObtained;Expiration=$cfg.DHCPLeaseExpires;Etat=$etat}
}
