#Requires -Version 5.1
<#
.SYNOPSIS
Lit les métadonnées d’un seul chemin UNC autorisé avec la session courante.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][ValidateLength(5,1024)][string]$Chemin)
if ($Chemin -notmatch '\A\\\\([A-Za-z0-9](?:[A-Za-z0-9.-]*[A-Za-z0-9])?)\\[^\\]+(?:\\[^\\]+)*\\?\z' -or
    $Chemin.Substring(2) -match '[:*?"<>|/\p{C}]' -or $Chemin -match '\\(?:\.{1,2}|[^\\]+[ .])(?:\\|\z)') {
    throw 'Chemin UNC invalide (exemple : \\serveur\partage\dossier).'
}
# Une connexion peut envoyer une authentification intégrée à la cible. Aucun contenu lu ni écrit.
try {
    $item = Get-Item -LiteralPath $Chemin -ErrorAction Stop
    [pscustomobject]@{Chemin=$Chemin;Accessible=$true;Type=if ($item.PSIsContainer) { 'Dossier' } else { 'Fichier' };Detail='Métadonnées accessibles'}
} catch { [pscustomobject]@{Chemin=$Chemin;Accessible=$false;Type=$null;Detail=$_.Exception.Message} }
