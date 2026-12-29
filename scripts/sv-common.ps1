# Hàm dùng chung cho script Windows của SafeSubmit (dot-source).
Set-StrictMode -Version 2.0
$script:SsRoot = Split-Path -Parent $PSScriptRoot

function Test-Cmd([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

function Get-SysPython {
    # Ưu tiên Python launcher của Windows (py -3), sau đó python, python3. Cần Python >= 3.11.
    $cands = @(@('py', '-3'), @('python'), @('python3'))
    foreach ($c in $cands) {
        if (-not (Test-Cmd $c[0])) { continue }
        $exe = $c[0]; $pre = @($c | Select-Object -Skip 1)
        $v = & $exe @pre -c "import sys;print('%d.%d' % sys.version_info[:2])" 2>$null
        if ($LASTEXITCODE -eq 0 -and $v -and [version]$v -ge [version]'3.11') { $arr = @($exe) + $pre; return , $arr }
    }
    throw 'Không thấy Python >= 3.11. Cài: winget install Python.Python.3.12 (rồi mở lại PowerShell).'
}

function Get-VenvPython {
    foreach ($rel in @('.venv/Scripts/python.exe', '.venv/bin/python')) {
        $p = Join-Path $script:SsRoot $rel
        if (Test-Path -LiteralPath $p) { return $p }
    }
    return $null
}

function Invoke-Py {
    # Chạy Python của venv; ném lỗi nếu mã thoát khác 0 (trừ khi -AllowFail).
    param([string[]]$PyArgs, [switch]$AllowFail)
    $py = Get-VenvPython
    if (-not $py) { throw 'Chưa có .venv. Chạy trước: .\scripts\setup-windows.ps1' }
    & $py @PyArgs
    if (-not $AllowFail -and $LASTEXITCODE -ne 0) { throw "python $($PyArgs -join ' ') lỗi, mã $LASTEXITCODE" }
    return $LASTEXITCODE
}
