# Đề tài A — SafeSubmit (Python/Flask/SQLite) · Bài tập lớn Kỹ thuật lập trình an toàn (CSE703153)

**Bộ code dành cho sinh viên.** Bạn nhận ứng dụng nộp bài/chấm điểm `safesubmit_v0.py` có **16 khuyết tật bảo mật cài sẵn (V01–V16)** cùng bộ test dùng chung (**32 đạt / 172 đỏ** trên v0). Theo từng lab, tìm nguyên nhân gốc, sửa mã, đưa test từ đỏ sang xanh, rồi nộp bằng chứng và tài liệu.

| Thư mục / tệp | Nội dung |
|---|---|
| `labs/` | `00_HuongDan_DeTai_A.md` (đọc trước), `01_DacTa_ChucNang.md` (đặc tả chức năng + ma trận quyền), Lab 1–8, Tuần 9–10 |
| `starter/` | v0 có lỗi V01–V16 + bộ test `tests/` + `requirements.txt`. Nơi bạn làm việc |
| `starter/docs/`, `starter/evidence/` | Thư mục trống để nộp tài liệu và bằng chứng trước/sau (`evidence/labN/`) |
| `scripts/` | Linux/macOS: `run-all.sh`, `collect_evidence.sh`. Windows: `setup-windows.ps1`, `run-all.ps1`, `test.ps1`, `run-web.ps1`, `collect_evidence.ps1` (+ `.bat`) |
| `WINDOWS.md` | Build/run/test trên Windows |
| `CHANGELOG.md` | Thay đổi của gói |

```bash
cd starter
pip install -r requirements.txt -r requirements-dev.txt
python -m pytest -q            # kỳ vọng: 32 pass / 172 fail
```
Windows (PowerShell):
```powershell
.\scripts\setup-windows.ps1
.\scripts\test.ps1
```
> `starter/` chứa lỗi cố ý — **không triển khai ra mạng**; chỉ thử tấn công trên máy của nhóm.
