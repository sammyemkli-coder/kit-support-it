#Requires -Version 5.1
<#
.SYNOPSIS
Valide hors ligne les liaisons terminales 1:1 d’un plan CSV, jamais le câblage réel.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$FichierCsv, [char]$Separateur=';')
$fichier = Get-Item -LiteralPath $FichierCsv -ErrorAction Stop
if ($fichier.PSIsContainer -or $fichier.Length -gt 5MB) { throw 'Fichier CSV local de 5 Mio maximum requis.' }
$colonnes = 'Prise','Baie','Panneau','PortPanneau','Switch','PortSwitch','VLAN'
$lignes = @(Import-Csv -LiteralPath $fichier.FullName -Delimiter $Separateur -Encoding UTF8 -ErrorAction Stop)
if (-not $lignes.Count) { throw 'Le plan ne contient aucune liaison.' }
foreach ($colonne in $colonnes) {
    if (-not $lignes[0].PSObject.Properties[$colonne]) { throw "Colonne manquante : $colonne" }
}
$clés = @{}; $anomalies = [Collections.Generic.List[string]]::new(); $index = 0
foreach ($ligne in $lignes) {
    $index++; $v = @{}; $complet = $true
    foreach ($colonne in $colonnes) {
        $v[$colonne] = ([string]$ligne.$colonne).Trim()
        if (-not $v[$colonne] -or $v[$colonne] -match '\p{C}') { $anomalies.Add("Entrée $index : champ $colonne vide ou invalide"); $complet = $false }
    }
    if (-not $complet) { continue }
    $vlan = 0
    if ($v.VLAN -notmatch '\A[0-9]{1,4}\z' -or -not [int]::TryParse($v.VLAN,[ref]$vlan) -or $vlan -lt 1 -or $vlan -gt 4094) { $anomalies.Add("Entrée $index : VLAN hors 1–4094") }
    foreach ($identite in @(
        @{Type='prise'; Parts=@($v.Prise)},
        @{Type='port panneau'; Parts=@($v.Baie,$v.Panneau,$v.PortPanneau)},
        @{Type='port switch'; Parts=@($v.Switch,$v.PortSwitch)}
    )) {
        $key = $identite.Type + ':' + (($identite.Parts | ForEach-Object { "$($_.Length):$_" }) -join '')
        if ($clés.ContainsKey($key)) { $anomalies.Add("Entrée $index : doublon $($identite.Type) (déjà à l’entrée $($clés[$key]))") }
        else { $clés[$key] = $index }
    }
}
[pscustomobject]@{Valide=($anomalies.Count -eq 0);Lignes=$lignes.Count;Anomalies=$anomalies.ToArray()}
