<#
.SYNOPSIS  Windows: chạy pytest trên starter/ (cây mã của nhóm), rồi bandit, ruff, DAST-lite, fuzz nếu đã có.
.EXAMPLE   .\scripts\run-all.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sv-common.ps1')
$env:PYTHONUTF8 = '1'
$tree = Join-Path $script:SsRoot 'starter'

function Invoke-Tree([string[]]$PyArgs) {
    Push-Location $tree
    try {
        $ErrorActionPreference = 'Continue'
        $out = & (Get-VenvPython) @PyArgs 2>&1
        $rc = $LASTEXITCODE
        return [pscustomobject]@{ Output = @($out | ForEach-Object { "$_" }); Rc = $rc }
    } finally { Pop-Location }
}
$targets = @()
if (Test-Path -LiteralPath (Join-Path $tree 'app')) { $targets += 'app' }
if (Test-Path -LiteralPath (Join-Path $tree 'ssctl.py')) { $targets += 'ssctl.py' }
if (-not $targets) { $targets = @('safesubmit_v0.py') }

'== pytest =='
$t = Invoke-Tree @('-m', 'pytest', '-o', 'addopts=', '-q', '-p', 'no:cacheprovider')
$t.Output | Select-Object -Last 1
"== bandit -ll -ii ($($targets -join ' ')) =="
$b = Invoke-Tree (@('-m', 'bandit', '-q', '-r') + $targets + @('-ll', '-ii'))
if ($b.Rc -eq 0) { 'sạch' } else { 'CÓ PHÁT HIỆN (hoặc chưa cài bandit)' }
'== ruff =='
(Invoke-Tree @('-m', 'ruff', 'check', '.')).Output | Select-Object -Last 1
if (Test-Path -LiteralPath (Join-Path $tree 'scripts/dast_lite.py')) { '== DAST-lite =='; (Invoke-Tree @('scripts/dast_lite.py')).Output | Select-Object -Last 1 }
if (Test-Path -LiteralPath (Join-Path $tree 'fuzz/fuzz_validators.py')) { '== fuzz =='; (Invoke-Tree @('fuzz/fuzz_validators.py', '20000')).Output | Select-Object -Last 1 }
exit $t.Rc
