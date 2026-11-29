#Requires -Version 5.1
<#
.SYNOPSIS
Lit la DACL d’un dossier sur le serveur ou le poste local. Ne calcule pas les droits effectifs.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][string]$Dossier)
if ($Dossier -notmatch '\A[A-Z]:\\' -or $Dossier -match '\p{C}') { throw 'Saisir un chemin absolu avec lettre de lecteur.' }
$item = Get-Item -LiteralPath $Dossier -ErrorAction Stop
if (-not $item.PSIsContainer) { throw 'Indiquer un dossier.' }
$acl = Get-Acl -LiteralPath $item.FullName -ErrorAction Stop
$acl.Access | Select-Object IdentityReference,FileSystemRights,AccessControlType,IsInherited,InheritanceFlags,PropagationFlags
