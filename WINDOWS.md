# SafeSubmit — Build / Run / Test trên Windows (bản sinh viên)

Áp dụng cho Windows 10/11 (x64), PowerShell 5.1 hoặc 7. Mọi lệnh chạy từ thư mục gốc của bộ code (`SafeSubmit_A_SinhVien`).

## 1. Cài đặt một lần

| Cần | Cài bằng | Ghi chú |
|---|---|---|
| Python ≥ 3.11 | `winget install Python.Python.3.12` | Chọn "Add python.exe to PATH" nếu cài tay; mở lại PowerShell sau khi cài |
| Git (tùy chọn) | `winget install Git.Git` | Nên `git config --global core.autocrlf false` (bộ code có `.gitattributes` chuẩn hóa xuống dòng) |

Nếu `winget` không nhận mã gói, dùng `winget search python` để tra lại mã hiện hành.

## 2. Bắt đầu nhanh (khuyến nghị)

```powershell
.\scripts\setup-windows.ps1     # tạo .venv, cài starter/requirements.txt + công cụ lab (pytest, hypothesis, bandit, ruff, pip-audit)
.\scripts\test.ps1              # toàn bộ test trên starter (kỳ vọng ở v0: ~32 đạt / ~172 lỗi)
.\scripts\test.ps1 -Lab 3       # chỉ test Lab 3
.\scripts\run-all.ps1           # pytest + bandit + ruff (+ DAST-lite, fuzz khi nhóm đã viết)
.\scripts\run-web.ps1           # GUI web tại http://127.0.0.1:5000
.\scripts\collect_evidence.ps1 -Label before   # lưu bằng chứng vào starter\evidence\labN\ (trước khi sửa)
.\scripts\collect_evidence.ps1 -Label after    # ... sau khi sửa
```
Mỗi script `.ps1` có bản `.bat` cùng tên (ví dụ `scripts\run-all.bat`) để chạy khi PowerShell chặn script.
Nếu gặp lỗi "running scripts is disabled": chạy một lần `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, hoặc dùng `.bat`, hoặc `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run-all.ps1`.

Trên Windows số test lỗi của `starter` có thể thấp hơn vài test vì hai kiểm tra bit quyền POSIX (Lab 6, Lab 9) bị bỏ qua — đó không phải lỗi.

## 3. Làm thủ công (không dùng script)

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
cd starter
pip install -r requirements.txt -r requirements-dev.txt
$env:SS_DB = "$PWD\safesubmit.db"
python safesubmit_v0.py                    # v0: http://127.0.0.1:5000 (debug=True là V10 — chỉ chạy trên máy cá nhân)
python -m pytest -q
ruff check . ; bandit -q -r safesubmit_v0.py
```
Sau khi nhóm tách gói `app/` (Lab 2) và sửa V10/V11, các biến môi trường mà ứng dụng của nhóm đọc (ví dụ khóa bí mật, cờ cookie `Secure`) do nhóm quy định — đặt bằng `$env:TEN = "gia-tri"` (PowerShell) hoặc `set TEN=gia-tri` (`cmd.exe`).

## 4. Khác biệt so với Linux và cách xử lý

| Chủ đề | Linux/macOS | Windows |
|---|---|---|
| Quyền tệp `0600`/`0700` | `os.open(..., 0o600)`, `makedirs(mode=0o700)` | Bit quyền POSIX **không có tác dụng**. Bảo vệ bằng ACL: `scripts\run-web.ps1` đặt dữ liệu ở `%LOCALAPPDATA%\SafeSubmit` và chạy `icacls /inheritance:r /grant:r "%USERNAME%:(OI)(CI)F"` (chỉ người dùng hiện tại). Hai test kiểm bit quyền (Lab 6, Lab 9) tự bỏ qua trên Windows |
| `O_NOFOLLOW` | Từ chối theo symlink | Hằng số này không tồn tại (mã dùng `getattr(os, "O_NOFOLLOW", 0)`). Vẫn có `O_EXCL` (tạo nguyên tử, không ghi đè); kết hợp với tên tệp lưu do máy chủ sinh (UUID) để không có đường dẫn do người dùng điều khiển |
| Chế độ nhị phân | Không phân biệt | Khi tạo tệp tải lên/xuất CSV dùng `os.O_BINARY` (nếu có) và ghi CSV với `newline=""` để không đổi `\n` thành `\r\n` |
| Mã hóa console | UTF-8 | Script đặt `PYTHONUTF8=1`; chương trình của nhóm nên đặt stdout/stderr UTF-8 nếu in tiếng Việt. Nếu tự chạy: `$env:PYTHONUTF8 = "1"` |
| Xuống dòng Git | LF | `.gitattributes` chuẩn hóa; tránh `core.autocrlf=true` làm đổi tệp mẫu/test |

## 5. Sự cố thường gặp

| Triệu chứng | Nguyên nhân / cách xử lý |
|---|---|
| `Không thấy Python >= 3.11` | Cài Python rồi mở lại PowerShell; kiểm `py -3 --version` |
| `database is locked` | Trình diệt virus/đồng bộ đám mây (OneDrive) giữ tệp `.db`; đặt `-DataDir` ra thư mục không đồng bộ, loại trừ khỏi quét |
| Lỗi xóa thư mục tạm khi chạy test | Windows không xóa tệp đang mở; đóng ứng dụng đang giữ tệp, chạy lại |
| Ký tự tiếng Việt thành `?` | `chcp 65001` và dùng Windows Terminal; đặt `PYTHONUTF8=1` |
| Cổng 5000 bị chiếm | `.\scripts\run-web.ps1 -Port 5001` |
| Đường dẫn dài > 260 ký tự | Đặt bộ code ở thư mục ngắn (ví dụ `C:\src\SafeSubmit_A`) hoặc bật LongPathsEnabled |
