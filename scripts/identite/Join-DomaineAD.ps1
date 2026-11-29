#Requires -Version 5.1
<#
.SYNOPSIS
Joint uniquement le poste Windows local à un domaine AD DS. -WhatIf ne contacte pas le domaine.
#>
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$Domaine, [string]$OU, [pscredential]$Credential)
$ErrorActionPreference = 'Stop'
$zone = $Domaine.TrimEnd('.')
if ($zone.Length -gt 228 -or $zone -notmatch '\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+\z' -or $zone -match '\A[0-9.]+\z') { throw 'Nom DNS de domaine qualifié attendu.' }
if ($OU -and ($OU -notmatch '\A(?:OU|CN)=' -or $OU -match '\p{C}')) { throw 'Indiquer le DN complet du conteneur ou de l''OU.' }
if (-not $PSCmdlet.ShouldProcess("$env:COMPUTERNAME vers $zone", 'Joindre au domaine AD DS ; redémarrage manuel ensuite')) { return }
$identite = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $identite.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Ouvrir une console locale élevée.' }
$os = Get-CimInstance Win32_OperatingSystem
$poste = Get-CimInstance Win32_ComputerSystem
if ($os.ProductType -ne 1) { throw 'Ce script est réservé aux postes clients Windows.' }
if ($poste.PartOfDomain) { throw "Poste déjà joint à $($poste.Domain). Pas de migration automatique." }
$dc = @(Resolve-DnsName -Name "_ldap._tcp.dc._msdcs.$zone." -Type SRV -DnsOnly -QuickTimeout | Where-Object { $_.Type -eq 'SRV' -and $_.Section -eq 'Answer' })
if (-not $dc.Count) { throw 'Aucun contrôleur AD publié. Vérifier DNS et réseau.' }
if (-not $Credential) { $Credential = Get-Credential -Message "Compte délégué pour joindre $zone" }
if (-not $Credential) { throw 'Jonction annulée.' }
$options = @{DomainName=$zone;Credential=$Credential;PassThru=$true;ErrorAction='Stop';Confirm=$false}
if ($OU) { $options.OUPath = $OU }
$resultat = Add-Computer @options
if (-not $resultat.HasSucceeded) { throw 'Jonction non confirmée. Examiner NetSetup.log avant de relancer.' }
Write-Warning 'Redémarrer dans la fenêtre autorisée, puis vérifier la jonction et une ouverture de session de test.'
$resultat
