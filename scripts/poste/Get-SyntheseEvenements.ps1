#Requires -Version 5.1
<#
.SYNOPSIS
Regroupe un échantillon borné d’erreurs Windows par source et ID, sans leur message.
#>
[CmdletBinding()]

param([ValidateSet('System','Application')][string]$Journal='System', [ValidateRange(1,168)][int]$Heures=24, [ValidateRange(1,1000)][int]$Max=200)
$filtre = @{LogName=$Journal;Level=1,2;StartTime=(Get-Date).AddHours(-$Heures)}
try {
    Get-WinEvent -FilterHashtable $filtre -MaxEvents $Max -ErrorAction Stop | Group-Object ProviderName,Id | Sort-Object Count -Descending | Select-Object @{N='SourceEtID';E={$_.Name}},@{N='Occurrences';E={$_.Count}}
} catch {
    if ($_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*') { throw }
    Write-Verbose 'Aucun événement correspondant.'
}
