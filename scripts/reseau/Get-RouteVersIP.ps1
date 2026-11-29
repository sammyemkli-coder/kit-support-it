#Requires -Version 5.1
<#
.SYNOPSIS
Indique le chemin sélectionné par Windows vers une IP. Ne valide pas le trafic de bout en bout.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][ipaddress]$Adresse)
Find-NetRoute -RemoteIPAddress $Adresse.ToString() -ErrorAction Stop | ForEach-Object {
    if ($_.PSObject.Properties['DestinationPrefix']) {
        [pscustomobject]@{Type='Route'; Interface=$_.InterfaceAlias; Prefixe=$_.DestinationPrefix; Valeur=$_.NextHop; Metrique=$_.RouteMetric}
    } elseif ($_.PSObject.Properties['IPAddress']) {
        [pscustomobject]@{Type='Source'; Interface=$_.InterfaceAlias; Prefixe=$_.PrefixLength; Valeur=$_.IPAddress; Metrique=$null}
    }
}
