#Requires -Version 5.1
<#
.SYNOPSIS
Liste les travaux d’une file locale/installée sans les titres ni propriétaires.
#>
[CmdletBinding()]

param([Parameter(Mandatory)][ValidateLength(1,260)][string]$File)
$fileTrouvee = @(Get-Printer -Name ([WildcardPattern]::Escape($File)) -ErrorAction Stop | Where-Object Name -eq $File)
if ($fileTrouvee.Count -ne 1) { throw "Nom exact d’une file installée requis." }
Get-PrintJob -PrinterObject $fileTrouvee[0] -ErrorAction Stop | Select-Object ID,JobStatus,Size,TotalPages
