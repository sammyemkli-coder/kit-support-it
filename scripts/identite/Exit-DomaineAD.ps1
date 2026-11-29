#Requires -Version 5.1
<#
.SYNOPSIS
Sort le poste client Windows local d'un domaine confirmé. Peut désactiver son objet ordinateur dans AD.
#>
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
    [Parameter(Mandatory)][string]$Domaine,
    [ValidatePattern('\A[A-Za-z0-9][A-Za-z0-9-]{0,14}\z')][string]$GroupeTravail='WORKGROUP',
    [switch]$AccesSecoursVerifie,
    [pscredential]$Credential
)
$ErrorActionPreference = 'Stop'
$zone = $Domaine.TrimEnd('.')
if ($zone.Length -gt 253 -or $zone -notmatch '\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+\z' -or $zone -match '\A[0-9.]+\z') { throw 'Nom DNS de domaine qualifié attendu.' }
if (-not $WhatIfPreference -and -not $AccesSecoursVerifie) { throw 'Tester un compte local de secours puis indiquer -AccesSecoursVerifie.' }
if (-not $PSCmdlet.ShouldProcess("$env:COMPUTERNAME : $zone vers $GroupeTravail", 'Quitter AD DS et désactiver le compte ordinateur ; redémarrage manuel ensuite')) { return }
$identite = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $identite.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Ouvrir une console locale élevée.' }
$os = Get-CimInstance Win32_OperatingSystem
$poste = Get-CimInstance Win32_ComputerSystem
if ($os.ProductType -ne 1) { throw 'Ce script est réservé aux postes clients Windows.' }
if (-not $poste.PartOfDomain -or $poste.Domain -ine $zone) { throw "Le poste ne fait pas partie du domaine attendu $zone. Aucun changement." }
if (-not $Credential) { $Credential = Get-Credential -Message "Compte délégué pour sortir de $zone" }
if (-not $Credential) { throw 'Sortie annulée.' }
$resultat = Remove-Computer -UnjoinDomainCredential $Credential -WorkgroupName $GroupeTravail -PassThru -Force -Confirm:$false -ErrorAction Stop
if (-not $resultat.HasSucceeded) { throw 'Sortie non confirmée. Examiner NetSetup.log avant de relancer.' }
Write-Warning 'Redémarrer dans la fenêtre autorisée, puis vérifier le groupe de travail et l''accès local.'
$resultat
