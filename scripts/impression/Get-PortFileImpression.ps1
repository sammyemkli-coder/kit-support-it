#Requires -Version 5.1
<#
.SYNOPSIS
Relie une file installée à son port et à sa destination configurée, sans envoyer de page.
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateLength(1,260)][string]$File)
$f = @(Get-Printer -ErrorAction Stop | Where-Object Name -eq $File)
if ($f.Count -ne 1) { throw 'Une file installée avec ce nom exact est requise.' }
# Une file avec pool d’impression peut désigner plusieurs ports.
$ports = @(Get-PrinterPort -ErrorAction Stop)
$nomComplet = $f[0].PortName
$noms = if (@($ports | Where-Object Name -eq $nomComplet).Count) { @($nomComplet) }
else { @($nomComplet -split ',' | ForEach-Object Trim) }
$tcp = @()
try { $tcp = @(Get-CimInstance -ClassName Win32_TCPIPPrinterPort -OperationTimeoutSec 8 -ErrorAction Stop) }
catch { Write-Verbose 'Le fournisseur Win32_TCPIPPrinterPort est indisponible.' }
foreach ($nom in $noms) {
    $p = $ports | Where-Object Name -eq $nom | Select-Object -First 1
    $standard = $tcp | Where-Object Name -eq $nom | Select-Object -First 1
    $code = if ($standard) { $standard.Protocol } else { $p.Protocol }
    $protocole = switch -Regex ([string]$code) {
        '^(?:1|RAW)$' { 'RAW' }
        '^(?:2|LPR)$' { 'LPR' }
        default { $null }
    }
    [pscustomobject]@{
        File=$f[0].Name; Pilote=$f[0].DriverName; Port=$nom
        Destination=if ($standard) { $standard.HostAddress } else { $p.PrinterHostAddress }
        PortTCP=if ($standard) { $standard.PortNumber } else { $p.PortNumber }
        Protocole=$protocole
        SNMPConfigure=if ($standard) { $standard.SNMPEnabled } else { $p.SNMPEnabled }
        Etat=if ($p -or $standard) { 'PortExpose' } else { 'PortNonExpose' }
    }
}
