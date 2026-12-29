# Lab 1 — Yêu cầu, rủi ro, baseline (Tuần 1) · phiên bản: v0 (baseline)

**Sửa:** không có (chỉ đo). **Test:** `pytest tests/test_lab1_2_baseline.py -k "not lab2"` — 5 test, **xanh ngay trên v0** (chứng minh chức năng chạy được trước khi sửa).

## Mục tiêu
Hiểu SafeSubmit làm gì, ai tấn công vào đâu, và dựng môi trường đo trước khi sửa bất cứ thứ gì.

## Bước 1. Dựng và chạy baseline
```bash
cd starter
pip install -r requirements.txt pytest hypothesis
python -m pytest -q          # kỳ vọng: 32 pass / 172 fail
```
Lưu đầu ra vào `evidence/lab1/baseline.txt` — bằng chứng "trước" cho mọi lab sau. Đọc `safesubmit_v0.py` (≈150 dòng), chạy thử bằng `SS_DB=/tmp/x.db python safesubmit_v0.py`.

## Bước 2. Chuẩn lập trình an toàn của nhóm
Viết `SECURE_CODING.md` (10–14 quy tắc, mỗi quy tắc có ví dụ đúng/sai và công cụ kiểm tra). Tham chiếu OWASP ASVS, CWE Top 25, CERT/PEP 8 và Flask Security Considerations.

## Bước 3. Tài sản, CIA, tác nhân, bề mặt
Liệt kê tài sản (mật khẩu, bài nộp, điểm, khóa phiên, nhật ký), mục tiêu CIA, tác nhân (sinh viên gian lận, sinh viên tò mò, giáo viên khác lớp, kẻ ẩn danh, admin sai), bề mặt (mỗi route, tải tệp, nhập sao lưu).

## Bước 4. Yêu cầu bảo mật và abuse case
Từ SR01 trở đi viết yêu cầu kiểm chứng được (ví dụ: *"tải tệp của người khác trả 404"*). Viết ≥ 6 abuse case dạng *"kẻ tấn công X làm Y để đạt Z"*.

## Bước 5. Sổ rủi ro (P×T)
`docs/risk_register.csv`: P, T ∈ 1..3, điểm = P×T, xếp hạng Cao/Trung bình/Thấp, biện pháp, trạng thái.

## Bước 6. Đo baseline
Chạy `bandit -r safesubmit_v0.py` và `ruff check --select E,F,B,S`; lưu vào `evidence/lab1/`.

## Lỗi thường gặp
Chạy test mà không đọc mã trước nên không biết route nào là bề mặt; viết abuse case chung chung không có tài sản cụ thể.

## Sản phẩm nộp
`SECURE_CODING.md`, `docs/requirements.md`, `docs/abuse_cases.md`, `docs/risk_register.csv`, `evidence/lab1/baseline.txt`; tag `v0`. **Mục báo cáo:** Bối cảnh và rủi ro.
