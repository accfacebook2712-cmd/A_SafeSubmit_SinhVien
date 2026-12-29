<#
.SYNOPSIS  Chạy pytest trên cây mã của nhóm (starter/).
.EXAMPLE   .\scripts\test.ps1                      # toàn bộ test
.EXAMPLE   .\scripts\test.ps1 -Lab 3               # chỉ test Lab 3
#>
[CmdletBinding()]
param(
    [ValidateSet('starter')][string]$Tree = 'starter',
    [ValidateRange(0, 9)][int]$Lab = 0,
    [string[]]$PytestArgs = @()
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sv-common.ps1')
$env:PYTHONUTF8 = '1'
$sel = @{ 1 = 'tests/test_lab1_2_baseline.py'; 2 = 'tests/test_lab1_2_baseline.py'; 3 = 'tests/test_lab3_input.py'; 4 = 'tests/test_lab4_injection.py'
          5 = 'tests/test_lab5_access.py'; 6 = 'tests/test_lab6_files.py'; 7 = 'tests/test_lab7_data.py'; 8 = 'tests/test_lab8_quality.py'; 9 = 'tests/test_lab9_ops.py' }
$a = @('-m', 'pytest', '-o', 'addopts=', '-q', '-p', 'no:cacheprovider')
if ($Lab -gt 0) {
    $a += $sel[$Lab]
    if ($Lab -eq 1) { $a += @('-k', 'not lab2') } elseif ($Lab -eq 2) { $a += @('-k', 'lab2') }
}
$a += $PytestArgs
Push-Location (Join-Path $script:SsRoot $Tree)
try { & (Get-VenvPython) @a; exit $LASTEXITCODE } finally { Pop-Location }
