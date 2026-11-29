#Requires -Version 5.1
<#
.SYNOPSIS
Résume les événements récents des journaux liés au symptôme, sans messages ni export brut.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('DHCP','Filaire8021X','Wifi8021X','GPO','Impression','SMB')][string]$Scenario,
    [ValidateRange(1,1440)][int]$Minutes=30,
    [ValidateRange(1,200)][int]$MaxParJournal=30
)
$journaux = @{
    DHCP=@('Microsoft-Windows-Dhcp-Client/Operational','Microsoft-Windows-Dhcp-Client/Admin')
    Filaire8021X=@('Microsoft-Windows-Wired-AutoConfig/Operational')
    Wifi8021X=@('Microsoft-Windows-WLAN-AutoConfig/Operational')
    GPO=@('Microsoft-Windows-GroupPolicy/Operational')
    Impression=@('Microsoft-Windows-PrintService/Admin','Microsoft-Windows-PrintService/Operational')
    SMB=@('Microsoft-Windows-SMBClient/Connectivity','Microsoft-Windows-SMBClient/Security','Microsoft-Windows-SMBClient/Operational')
}
function Etat-Journal([string]$Nom,[string]$Etat,[string]$Detail='') {
    [pscustomobject]@{Journal=$Nom;Etat=$Etat;Heure=$null;ID=$null;Source=$null;Niveau=$null;Detail=$Detail}
}
$debut = (Get-Date).AddMinutes(-$Minutes)
foreach ($journal in $journaux[$Scenario]) {
    try {
        $info = Get-WinEvent -ListLog $journal -ErrorAction Stop
        if (-not $info.IsEnabled) { Etat-Journal $journal 'Desactive'; continue }
        Get-WinEvent -FilterHashtable @{LogName=$journal;StartTime=$debut} -MaxEvents $MaxParJournal -ErrorAction Stop |
            ForEach-Object { [pscustomobject]@{Journal=$journal;Etat='Evenement';Heure=$_.TimeCreated;ID=$_.Id;Source=$_.ProviderName;Niveau=$_.Level;Detail=''} }
    } catch {
        if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { Etat-Journal $journal 'Vide' }
        else { Etat-Journal $journal 'Indisponible' $_.FullyQualifiedErrorId }
    }
}
