#Requires -Version 5.1
<#
.SYNOPSIS
Relie file, pilote, port et état du spouleur local. Ne modifie rien.
#>
[CmdletBinding()]

param()
$spouleur = Get-Service Spooler -ErrorAction Stop
if ($spouleur.Status -ne 'Running') { Write-Warning "Spouleur local : $($spouleur.Status). Aucun inventaire fiable."; return }
Get-Printer -ErrorAction Stop | Select-Object Name,DriverName,PortName,PrinterStatus,Shared
