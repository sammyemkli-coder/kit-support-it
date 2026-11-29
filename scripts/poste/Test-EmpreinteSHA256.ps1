#Requires -Version 5.1
<#
.SYNOPSIS
Compare hors ligne un fichier avec un SHA-256 obtenu par un canal de confiance.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Fichier, [Parameter(Mandatory)][ValidatePattern('\A[0-9A-Fa-f]{64}\z')][string]$SHA256Attendu)
$hash = Get-FileHash -LiteralPath $Fichier -Algorithm SHA256 -ErrorAction Stop
[pscustomobject]@{Fichier=$hash.Path; SHA256=$hash.Hash; Correspond=($hash.Hash -ieq $SHA256Attendu)}
