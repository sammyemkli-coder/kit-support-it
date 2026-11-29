#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$script:count = 0
function Check([bool]$Condition, [string]$Label) {
    if (-not $Condition) { throw "Échec : $Label" }
    $script:count++
    Write-Output "OK : $Label"
}
function Reject([scriptblock]$Action, [string]$Expected) {
    $message = ''
    try { & $Action | Out-Null } catch { $message = $_.Exception.Message }
    Check ($message -like "*$Expected*") "rejet attendu : $Expected"
}
$files = @(Get-ChildItem (Join-Path $root 'scripts') -Filter '*.ps1' -Recurse -File)
Check ($files.Count -ge 15) 'catalogue de scripts individuels'
foreach ($file in $files) {
    $syntaxErrors = $null
    $tokens = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$syntaxErrors)
    Check ($syntaxErrors.Count -eq 0) "syntaxe PowerShell : $($file.Name)"
    Check (-not $ast.Find({param($node) $node -is [System.Management.Automation.Language.CommandAst] -and ($node.InvocationOperator -eq 'Dot' -or $node.GetCommandName() -eq 'Import-Module')}, $true)) "aucune dépendance de script : $($file.Name)"
}
function ScriptPath([string]$Relative) { Join-Path $root "scripts\$Relative.ps1" }
$subnet = ScriptPath 'reseau\Test-SubnetIPv4'
$tcp = ScriptPath 'reseau\Test-PortTCP'
$dns = ScriptPath 'reseau\Resolve-NomDNS'
$smb = ScriptPath 'partages\Test-CheminSMB'
$patching = ScriptPath 'reseau\Test-PlanBrassage'
$hash = ScriptPath 'poste\Test-EmpreinteSHA256'
$cidr = & $subnet -Adresse '192.0.2.99' -SousReseau '192.0.2.78/26'
Check ($cidr.DansPlage -and $cidr.Reseau -eq '192.0.2.64' -and $cidr.DerniereAdresse -eq '192.0.2.127') 'CIDR /26 et base normalisée'
$cidr = & $subnet -Adresse '198.51.100.99' -SousReseau '192.0.2.4/0'
Check ($cidr.DansPlage -and $cidr.Reseau -eq '0.0.0.0' -and $cidr.DerniereAdresse -eq '255.255.255.255') 'CIDR /0'
$cidr = & $subnet -Adresse '192.0.2.4' -SousReseau '192.0.2.3/32'
Check (-not $cidr.DansPlage -and $cidr.Reseau -eq $cidr.DerniereAdresse) 'CIDR /32 hors plage'
Reject { & $subnet -Adresse '127.1' -SousReseau '127.0.0.0/8' } 'IPv4'
Reject { & $subnet -Adresse '192.0.2.3' -SousReseau '192.0.2.0/33' } 'CIDR'
Reject { & $tcp -Cible '127.0.0.1' -Port 0 } 'Port'
Reject { & $dns -Nom 'https://example.test' } 'nom DNS'
Reject { & $smb -Chemin 'C:\Temp' } 'UNC'
Reject { & $smb -Chemin '\\?\C$\Temp' } 'UNC'
Reject { & $smb -Chemin '\\example.test\data\..\secrets' } 'UNC'
$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0)
try {
    $listener.Start()
    $port = ([Net.IPEndPoint]$listener.LocalEndpoint).Port
    $result = & $tcp -Cible '127.0.0.1' -Port $port
    Check ($result.Ouvert -and $result.Port -eq $port) 'connexion TCP sur boucle locale'
} finally { $listener.Stop() }
Check (-not (& $tcp -Cible '127.0.0.1' -Port $port).Ouvert) 'port local fermé'
$result = & $patching -FichierCsv (Join-Path $root 'modeles/brassage-exemple.csv')
Check ($result.Valide -and $result.Lignes -eq 3) 'plan de brassage valide'
$invalid = Join-Path $root 'tests/fixtures/brassage-invalide.csv'
$result = & $patching -FichierCsv $invalid
Check (-not $result.Valide -and $result.Anomalies.Count -eq 4) 'plan : doublons de prise, panneau, port et VLAN invalide'
$filePath = Join-Path $root 'tests/fixtures/fichier-vide.txt'
$known = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
Check ((& $hash -Fichier $filePath -SHA256Attendu $known).Correspond) 'SHA-256 connu'
Check (-not (& $hash -Fichier $filePath -SHA256Attendu ('0'*64)).Correspond) 'SHA-256 différent'
Write-Output "$script:count vérifications réussies."
