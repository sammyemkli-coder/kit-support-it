#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$scripts = Join-Path (Split-Path $PSScriptRoot) 'scripts/identite'
function Expect-Rejection([scriptblock]$Step, [string]$Reason) {
    try { & $Step | Out-Null; throw 'Test : le script aurait dû refuser.' }
    catch { if ($_.Exception.Message -notlike "*$Reason*") { throw } }
}
& (Join-Path $scripts 'Join-DomaineAD.ps1') -Domaine 'ad.example.test' -WhatIf
& (Join-Path $scripts 'Exit-DomaineAD.ps1') -Domaine 'ad.example.test' -WhatIf
Expect-Rejection { & (Join-Path $scripts 'Join-DomaineAD.ps1') -Domaine 'https://example.test' -WhatIf } 'DNS'
Expect-Rejection { & (Join-Path $scripts 'Exit-DomaineAD.ps1') -Domaine 'ad.example.test' -Confirm:$false } 'secours'
'OK : simulations Windows et refus sans accès local vérifié.'
