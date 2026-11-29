#Requires -Version 5.1
<#
.SYNOPSIS
Trie les volumes fixes par place restante et indique ceux sous le seuil.
#>
[CmdletBinding()]

param([ValidateRange(0,100)][int]$SeuilPourcent=15)
Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' -OperationTimeoutSec 8 -ErrorAction Stop | Where-Object { $_.Size -gt 0 -and $null -ne $_.FreeSpace } | ForEach-Object {
    $ratio = 100*$_.FreeSpace/$_.Size
    [pscustomobject]@{Volume=$_.DeviceID;LibreGio=[math]::Round($_.FreeSpace/1GB,2);TotalGio=[math]::Round($_.Size/1GB,2);LibrePct=[math]::Round($ratio,1);SousSeuil=($ratio -lt $SeuilPourcent)}
} | Sort-Object LibrePct
