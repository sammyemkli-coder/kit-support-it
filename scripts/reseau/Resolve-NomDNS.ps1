#Requires -Version 5.1
<#
.SYNOPSIS
Compare les réponses A et AAAA sur le DNS du client ou un résolveur indiqué.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Nom, [ipaddress]$Serveur)
if ($Nom.TrimEnd('.').Length -gt 253 -or $Nom -match '\A[0-9.]+\z' -or $Nom -notmatch '\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)*\.?\z') { throw 'Saisir un nom DNS, pas une URL ni une IP.' }
$requete = @{Name=$Nom;DnsOnly=$true;NoHostsFile=$true;QuickTimeout=$true;ErrorAction='Stop'}
if ($Serveur) { $requete.Server = $Serveur.ToString() }
foreach ($type in 'A','AAAA') {
    try {
        $resultat = @(Resolve-DnsName @requete -Type $type | Where-Object Section -eq Answer)
        $adresses = @($resultat | Where-Object Type -eq $type | ForEach-Object IPAddress)
        [pscustomobject]@{Nom=$Nom;Type=$type;Adresses=$adresses;Detail=if ($adresses.Count) { 'Réponse' } else { 'Aucune adresse de ce type' }}
    } catch { [pscustomobject]@{Nom=$Nom;Type=$type;Adresses=@();Detail=$_.Exception.Message} }
}
