#Requires -Version 5.1
<#
.SYNOPSIS
Sépare la politique SMB locale des connexions déjà établies. Ne se connecte à aucun serveur.
#>
[CmdletBinding()]
param([ValidateLength(1,253)][string]$Serveur)
$cfg = Get-SmbClientConfiguration -ErrorAction Stop
$etat = 'Lu'
$detail = ''
try {
    $connexions = @(Get-SmbConnection -ErrorAction Stop |
        Where-Object { -not $Serveur -or $_.ServerName.TrimEnd('.') -eq $Serveur.TrimEnd('.') } |
        ForEach-Object { [pscustomobject]@{Serveur=$_.ServerName;Partage=$_.ShareName;Dialecte=$_.Dialect;Chiffrement=$_.Encrypted;ChampSigned=$_.Signed} })
} catch {
    $etat = 'Indisponible'; $detail = $_.FullyQualifiedErrorId; $connexions = @()
}
[pscustomobject]@{SignatureExigee=$cfg.RequireSecuritySignature;InviteAutorise=$cfg.EnableInsecureGuestLogons;ChiffrementExige=$cfg.RequireEncryption;EtatConnexions=$etat;Detail=$detail;Connexions=$connexions}
