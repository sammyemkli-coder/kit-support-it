#Requires -Version 5.1
<#
.SYNOPSIS
Consulte le fuseau, W32Time et la source de temps. Ne resynchronise pas.
#>
[CmdletBinding()]

param()
$service = Get-Service -Name W32Time -ErrorAction Stop
$source = & "$env:SystemRoot\System32\w32tm.exe" /query /source
[pscustomobject]@{Heure=(Get-Date -Format o);Fuseau=[TimeZoneInfo]::Local.Id;Service=$service.Status;CodeSortie=$LASTEXITCODE;Source=($source -join [Environment]::NewLine)}
