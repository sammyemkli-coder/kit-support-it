#Requires -Version 5.1
<#
.SYNOPSIS
Vérifie hors ligne si une adresse IPv4 appartient au CIDR indiqué.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Adresse, [Parameter(Mandatory)][string]$SousReseau)
function Convert-IPv4([string]$Texte) {
    if ($Texte -notmatch '\A(?:0|[1-9][0-9]{0,2})(?:\.(?:0|[1-9][0-9]{0,2})){3}\z') { throw 'Adresse IPv4 décimale invalide.' }
    $nombre = [uint64]0
    foreach ($partie in $Texte.Split('.')) {
        if ([int]$partie -gt 255) { throw 'Octet IPv4 supérieur à 255.' }
        $nombre = ($nombre -shl 8) + [int]$partie
    }
    return $nombre
}
function Format-IPv4([uint64]$Valeur) {
    '{0}.{1}.{2}.{3}' -f ($Valeur -shr 24), (($Valeur -shr 16) -band 255), (($Valeur -shr 8) -band 255), ($Valeur -band 255)
}
if ($SousReseau -notmatch '\A([0-9.]+)/([0-9]|[1-2][0-9]|3[0-2])\z') { throw 'Sous-réseau CIDR IPv4 attendu (préfixe 0 à 32).' }
$prefixe = [int]$Matches[2]
$baseIP = Convert-IPv4 $Matches[1]
$ip = Convert-IPv4 $Adresse
$masqueHote = ([uint64]1 -shl (32-$prefixe)) - 1
$reseau = $baseIP -band (4294967295L -bxor $masqueHote)
$derniere = $reseau + $masqueHote
[pscustomobject]@{Adresse=$Adresse; Prefixe=$prefixe; Reseau=(Format-IPv4 $reseau); DerniereAdresse=(Format-IPv4 $derniere); DansPlage=($ip -ge $reseau -and $ip -le $derniere)}
