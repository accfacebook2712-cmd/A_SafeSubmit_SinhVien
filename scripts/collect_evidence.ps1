<#
.SYNOPSIS  Windows: thu thập bằng chứng pytest theo từng lab vào starter\evidence\labN\pytest_<Label>.txt
.EXAMPLE   .\scripts\collect_evidence.ps1 -Label before            # trước khi sửa
.EXAMPLE   .\scripts\collect_evidence.ps1 -Label after -Only lab3  # sau khi sửa Lab 3
#>
[CmdletBinding()]
param([ValidateSet('before', 'after')][string]$Label = 'before', [string]$Only = '')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sv-common.ps1')
$root = $script:SsRoot
$ev = Join-Path $root 'starter/evidence'
$env:PYTHONUTF8 = '1'
$py = Get-VenvPython
if (-not $py) { throw 'Chưa có .venv. Chạy trước: .\scripts\setup-windows.ps1' }
$sel = [ordered]@{
    lab1 = @('tests/test_lab1_2_baseline.py', '-k', 'not lab2')
    lab2 = @('tests/test_lab1_2_baseline.py', '-k', 'lab2')
    lab3 = @('tests/test_lab3_input.py')
    lab4 = @('tests/test_lab4_injection.py')
    lab5 = @('tests/test_lab5_access.py')
    lab6 = @('tests/test_lab6_files.py')
    lab7 = @('tests/test_lab7_data.py')
    lab8 = @('tests/test_lab8_quality.py')
}
function Save-Text([string]$Path, $Lines) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
    [System.IO.File]::WriteAllLines($Path, [string[]]@($Lines), (New-Object System.Text.UTF8Encoding($false)))
}
function Run-In([string[]]$PyArgs) {
    Push-Location (Join-Path $root 'starter')
    try {
        $ErrorActionPreference = 'Continue'
        $out = & $py @PyArgs 2>&1
        return [pscustomobject]@{ Lines = @($out | ForEach-Object { "$_" }); Rc = $LASTEXITCODE }
    } finally { Pop-Location }
}
foreach ($lab in $sel.Keys) {
    if ($Only -and $Only -ne $lab) { continue }
    $r = Run-In (@('-m', 'pytest') + $sel[$lab] + @('-q', '-o', 'addopts=', '-p', 'no:cacheprovider', '--tb=no'))
    Save-Text (Join-Path $ev "$lab/pytest_$Label.txt") ($r.Lines | Select-Object -Last 400)
}
if (-not $Only -or $Only -eq 'lab8') {
    $targets = @()
    if (Test-Path -LiteralPath (Join-Path $root 'starter/app')) { $targets += 'app' }
    if (Test-Path -LiteralPath (Join-Path $root 'starter/ssctl.py')) { $targets += 'ssctl.py' }
    if (-not $targets) { $targets = @('safesubmit_v0.py') }
    $r = Run-In (@('-m', 'bandit', '-q', '-r') + $targets + @('-f', 'txt'))
    Save-Text (Join-Path $ev "lab8/bandit_$Label.txt") ($r.Lines | Where-Object { $_ -notmatch 'WARNING' })
    $r = Run-In (@('-m', 'ruff', 'check', '--select', 'E,F,B,S', '--isolated', '--line-length', '130') + $targets)
    Save-Text (Join-Path $ev "lab8/ruff_$Label.txt") ($r.Lines | Select-Object -Last 150)
}
Write-Host "xong: $ev (nhãn: $Label)"
