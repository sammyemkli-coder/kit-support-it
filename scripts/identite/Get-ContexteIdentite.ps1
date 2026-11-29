#Requires -Version 5.1
<#
.SYNOPSIS
Distingue état de jonction AD locale, identité de la session et domaines observés.
#>
[CmdletBinding()]

param()
$pc = Get-CimInstance -ClassName Win32_ComputerSystem -OperationTimeoutSec 8 -ErrorAction Stop
[pscustomobject]@{Poste=$pc.Name;Session=[Security.Principal.WindowsIdentity]::GetCurrent().Name;JointAD=$pc.PartOfDomain;DomaineOuGroupe=$pc.Domain;DomaineSession=$env:USERDNSDOMAIN;ServeurLogon=$env:LOGONSERVER}
# Pour Entra, compléter avec dsregcmd /status dans la session concernée.
