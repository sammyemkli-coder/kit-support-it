#Requires -Version 5.1
<#
.SYNOPSIS
Teste le canal sécurisé du membre AD local, jamais celui d’un contrôleur. Aucune réparation.
#>
[CmdletBinding()]
param()
$pc = Get-CimInstance -ClassName Win32_ComputerSystem -OperationTimeoutSec 8 -ErrorAction Stop
if (-not $pc.PartOfDomain -or $pc.DomainRole -in 4,5) {
    [pscustomobject]@{Domaine=$pc.Domain;Etat='NonApplicable';Detail='Poste non joint à AD ou contrôleur de domaine.'}
    return
}
try {
    $ok = Test-ComputerSecureChannel -ErrorAction Stop
    [pscustomobject]@{Domaine=$pc.Domain;Etat=if ($ok) { 'OK' } else { 'NonConfirme' };Detail=if (-not $ok) { 'Vérifier accès DC, DNS, heure et Netlogon avant toute réparation.' }}
} catch {
    [pscustomobject]@{Domaine=$pc.Domain;Etat='NonTeste';Detail=$_.Exception.Message}
}
