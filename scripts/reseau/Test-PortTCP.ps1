#Requires -Version 5.1
<#
.SYNOPSIS
Teste un seul port TCP sur une seule cible autorisée, sans requête applicative.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Cible, [Parameter(Mandatory)][ValidateRange(1,65535)][int]$Port, [ValidateRange(250,15000)][int]$DelaiMs=4000)
$ip = $null
if ([Net.IPAddress]::TryParse($Cible,[ref]$ip)) {
    if ($ip.AddressFamily -eq 'InterNetwork' -and $ip.ToString() -cne $Cible) { throw 'Utiliser une IPv4 décimale non ambiguë.' }
} elseif ($Cible.TrimEnd('.').Length -gt 253 -or $Cible -match '\A[0-9.]+\z' -or $Cible -notmatch '\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)*\.?\z') {
    throw 'Cible attendue : nom DNS ou adresse IP, pas une URL.'
}
$client = [Net.Sockets.TcpClient]::new()
$ouvert = $false
$detail = 'Délai dépassé'
try {
    if ($client.ConnectAsync($Cible,$Port).Wait($DelaiMs)) {
        $ouvert = $client.Connected
        $detail = if ($ouvert) { 'TCP établi' } else { 'Connexion non établie' }
    }
} catch { $detail = $_.Exception.GetBaseException().Message }
finally { $client.Dispose() }
[pscustomobject]@{Cible=$Cible; Port=$Port; Ouvert=$ouvert; Detail=$detail}
