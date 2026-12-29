<#
.SYNOPSIS  Chạy SafeSubmit (web GUI) trên Windows, dữ liệu trong %LOCALAPPDATA%\SafeSubmit (chỉ người dùng hiện tại truy cập được).
.DESCRIPTION
  - Chạy `python -m app` nếu starter/ đã có gói app/ (sau Lab 2), nếu chưa thì chạy safesubmit_v0.py.
  - Tự sinh SS_SECRET_KEY (>= 32 ký tự) nếu chưa đặt; lưu trong %LOCALAPPDATA%\SafeSubmit\secret.key.
  - Windows không có chmod 0600: thư mục dữ liệu được đặt ACL "chỉ chủ sở hữu" bằng icacls (bỏ kế thừa).
  - Mặc định HTTP cục bộ (SS_COOKIE_SECURE=0). Triển khai thật: đặt sau HTTPS và để SS_COOKIE_SECURE=1.
.EXAMPLE   .\scripts\run-web.ps1 -Port 5000
#>
[CmdletBinding()]
param(
    [string]$DataDir = $(if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'SafeSubmit' } else { Join-Path $HOME '.safesubmit' }),
    [int]$Port = 5000,
    [switch]$Https
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'sv-common.ps1')
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
if ($env:OS -eq 'Windows_NT') {
    # /inheritance:r bỏ quyền kế thừa; cấp toàn quyền riêng cho người dùng hiện tại (OI)(CI = áp dụng cho tệp/thư mục con)
    & icacls $DataDir /inheritance:r /grant:r "$($env:USERNAME):(OI)(CI)F" | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Warning "icacls không đặt được ACL cho $DataDir (mã $LASTEXITCODE)" }
}
$keyFile = Join-Path $DataDir 'secret.key'
if (-not $env:SS_SECRET_KEY) {
    if (-not (Test-Path -LiteralPath $keyFile)) {
        $gen = (& (Get-VenvPython) -c 'import secrets;print(secrets.token_urlsafe(48))')
        [System.IO.File]::WriteAllText($keyFile, $gen.Trim())
    }
    $env:SS_SECRET_KEY = (Get-Content -LiteralPath $keyFile -Raw).Trim()
}
$env:SS_DATA_DIR = $DataDir
$env:SS_PORT = "$Port"
$env:SS_COOKIE_SECURE = $(if ($Https) { '1' } else { '0' })
$env:PYTHONUTF8 = '1'
Push-Location (Join-Path $script:SsRoot 'starter')
try {
    Write-Host "SafeSubmit tại http://127.0.0.1:$Port  (dữ liệu: $DataDir)"
    if (Test-Path -LiteralPath (Join-Path (Get-Location) 'app/__main__.py')) { & (Get-VenvPython) -m app }
    else { $env:SS_DB = (Join-Path $DataDir 'safesubmit.db'); & (Get-VenvPython) safesubmit_v0.py }   # v0 (một tệp) cho tới khi nhóm tách gói app/ ở Lab 2
} finally { Pop-Location }
