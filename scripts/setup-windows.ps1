<#
.SYNOPSIS  Tạo .venv và cài phụ thuộc của SafeSubmit trên Windows (starter/requirements.txt + công cụ lab: pytest, hypothesis, bandit, ruff, pip-audit, pip-tools).
.EXAMPLE   .\scripts\setup-windows.ps1
#>
[CmdletBinding()]
param([switch]$Recreate)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sv-common.ps1')
$root = $script:SsRoot
$venv = Join-Path $root '.venv'
if ($Recreate -and (Test-Path -LiteralPath $venv)) { Remove-Item -LiteralPath $venv -Recurse -Force }
if (-not (Get-VenvPython)) {
    $sys = Get-SysPython
    $exe = $sys[0]; $pre = @($sys | Select-Object -Skip 1)
    & $exe @pre -m venv $venv
    if ($LASTEXITCODE -ne 0) { throw 'Tạo venv lỗi' }
}
$null = Invoke-Py @('-m', 'pip', 'install', '--upgrade', 'pip')
$null = Invoke-Py @('-m', 'pip', 'install', '-r', (Join-Path $root 'starter/requirements.txt'))
$null = Invoke-Py @('-m', 'pip', 'install', '-r', (Join-Path $root 'starter/requirements-dev.txt'))
Write-Host 'Xong. Chạy tiếp: .\scripts\test.ps1'
