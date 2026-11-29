#Requires -Version 5.1
<#
.SYNOPSIS
Résout les SRV des contrôleurs d’un domaine AD. Ne requiert pas RSAT.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Domaine, [ipaddress]$ServeurDNS)
$zone = $Domaine.TrimEnd('.')
if ($zone.Length -gt 228 -or $zone -notmatch '\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+\z' -or $zone -match '\A[0-9.]+\z') { throw 'Nom DNS de domaine qualifié attendu.' }
$requete = @{Name="_ldap._tcp.dc._msdcs.$zone.";Type='SRV';DnsOnly=$true;QuickTimeout=$true;ErrorAction='Stop'}
if ($ServeurDNS) { $requete.Server = $ServeurDNS.ToString() }
Resolve-DnsName @requete | Where-Object { $_.Section -eq 'Answer' -and $_.Type -eq 'SRV' } | Select-Object NameTarget,Port,Priority,Weight
