#Requires -Version 5.1
<#
.SYNOPSIS
Retourne le code de sortie et le rapport RSoP de la portée choisie.
#>
[CmdletBinding()]

param([ValidateSet('user','computer')][string]$Portee = 'user')
$rapport = & "$env:SystemRoot\System32\gpresult.exe" /r /scope $Portee
[pscustomobject]@{Portee=$Portee; CodeSortie=$LASTEXITCODE; Rapport=($rapport -join [Environment]::NewLine)}
