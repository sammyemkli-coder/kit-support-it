#Requires -Version 5.1
<#
.SYNOPSIS
Liste les mappages SMB visibles dans la session, y compris ceux sans lettre.
#>
[CmdletBinding()]

param()
Get-SmbMapping -ErrorAction Stop | Select-Object LocalPath,RemotePath,Status
