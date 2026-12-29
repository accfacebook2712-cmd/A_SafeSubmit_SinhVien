# Hướng dẫn chung — Đề tài A: SafeSubmit (CSE703153 Kỹ thuật lập trình an toàn)

Ngôn ngữ: **Python 3.11+**, Flask, SQLite (`sqlite3`), Jinja2, pytest, bandit, pip-audit. Giao diện: web (GUI) và CLI `ssctl`.

## Cách làm
Nhóm nhận `starter/` (kèm đặc tả ở `labs/01_DacTa_ChucNang.md`) (chính là `safesubmit_v0.py` gốc, có lỗi **V01–V16**) cùng bộ test dùng chung `starter/tests/`. Mỗi lab sửa một nhóm lỗi, làm cho nhóm test tương ứng chuyển từ đỏ sang xanh, rồi gắn tag `v1…v6`, cuối cùng `v1.0.0`.

```bash
cd starter && pip install -r requirements.txt pytest hypothesis
python -m pytest -q                     # kỳ vọng: 32 pass / 172 fail
python -m pytest tests/test_lab3_input.py -q   # chạy theo lab
```
Test không import trực tiếp mã nhóm mà đi qua `tests/conftest.py` (adapter). Các tệp `test_*.py` là bộ test chung — **không sửa**. Khi nhóm tái cấu trúc ở Lab 2 thành gói `app/`, nhóm **tự viết lại `conftest.py`**: giữ nguyên các phương thức của lớp `Env` mà test gọi (`client`, `get`, `post`, `login`, `upload`, `grade`, `db`, `make_user`, `make_assignment`, `make_submission_raw`, `score_of`, `version_of`, `pw_hash_of`, `default_config_app`, `start_without_secret`…) nhưng cài đặt theo thiết kế của nhóm (cách tạo app, lược đồ CSDL, tên trường CSRF/phiên bản…). Đọc kỹ cách các test dùng `env`/`world` để suy ra hợp đồng này.

## Bảng lỗi
| Mã | Lỗi | CWE | Lab | Test |
|---|---|---|---|---|
| V01 | SQLi đăng nhập, tìm kiếm | 89 | 4 | `test_lab4_injection` |
| V02 | XSS (ghi chú, nhận xét, tìm kiếm) | 79 | 4 | `test_lab4_injection` |
| V03 | Mật khẩu MD5 | 916 | 5 | `test_lab5_access` |
| V04 | Path traversal (tải, tên tệp) | 22 | 3 | `test_lab3_input` |
| V05 | IDOR bài nộp | 639 | 5 | `test_lab5_access` (ma trận) |
| V06 | Thiếu CSRF khi chấm | 352 | 5 | `test_lab5_access` |
| V07 | TOCTOU lưu tệp | 367 | 6 | `test_lab6_files` |
| V08 | `pickle.loads` sao lưu | 502 | 7 | `test_lab7_data` |
| V09 | Điểm không kiểm miền | 20 | 7 | `test_lab7_data` |
| V10 | `debug=True` | 489 | 8/9 | `test_lab8_quality` |
| V11 | Khóa `"dev"`, cookie trần | 798/614 | 5 | `test_lab5_access` |
| V12 | Đua giới hạn 3 lần | 362 | 6 | `test_lab6_files` |
| V13 | Tải lên không giới hạn loại/cỡ | 434 | 6 | `test_lab6_files` |
| V14 | CSV injection | 1236 | 7 | `test_lab7_data` |
| V15 | Phụ thuộc không ghim, không quét CVE | 1104 | 7 | `test_lab7_data` |
| V16 | `str.format` với mẫu người dùng | 134 | 3 | `test_lab3_input` |

## Test mỗi lab trên starter (đo thật)
| Lab | Pass | Fail |
|---|---|---|
| 1 | 5 | 0 |
| 2 | 2 | 1 |
| 3 | 2 | 20 |
| 4 | 4 | 15 |
| 5 | 9 | 41 |
| 6 | 5 | 17 |
| 7 | 4 | 58 |
| 8 | 1 | 17 |
| **Tổng** | **32** | **172** |

Một số test xanh ngay trên v0 là *test bảo vệ hồi quy* (ví dụ chặn người khác chấm điểm vì v0 đã kiểm vai trò); chúng phải còn xanh sau mọi lab.

## Chấm điểm (6 điểm mỗi lab)
Sửa đúng gốc (2) · bằng chứng trước/sau (2) · test hồi quy (1) · tài liệu, triage, báo cáo (1).

## Ma trận quyền đích (v3)
Xem `labs/01_DacTa_ChucNang.md`. Tóm tắt: sinh viên nộp và xem/tải bài của mình; giáo viên xem, chấm, tải, xuất, nhập trong lớp của mình; admin chỉ quản lý tài khoản và audit; tài nguyên người khác → 404.

## Môi trường Windows (v2.0.0)
Sinh viên dùng Windows làm theo `WINDOWS.md` ở thư mục gốc. Đối chiếu lệnh trong các lab:

| Lệnh trong lab (bash) | Windows (PowerShell) |
|---|---|
| `pip install -r requirements.txt` | `.\scripts\setup-windows.ps1` (tạo `.venv`, cài bản ghim băm) |
| `python -m pytest -q` | `.\scripts\test.ps1` hoặc `.\scripts\test.ps1 -Tree starter -Lab 3` |
| `scripts/run-all.sh` | `.\scripts\run-all.ps1` |
| `export SS_SECRET_KEY=...` | `$env:SS_SECRET_KEY = "..."` |
| `python safesubmit_v0.py` (v0) / `python -m app` (sau Lab 2) | `.\scripts\run-web.ps1` |
| `chmod 600 tệp` | Không có tác dụng; dùng ACL (`icacls`) — xem mục "Khác biệt" trong `WINDOWS.md` |
