# Lab 7 — Miền giá trị, dữ liệu trao đổi, phụ thuộc (Tuần 7) · phiên bản: v4 → v5

**Sửa:** **V09** (điểm không kiểm tra), **V08** (`pickle.loads`), **V14** (CSV injection), **V15** (phụ thuộc không ghim). **Test:** `pytest tests/test_lab7_data.py` — starter 4 pass / 58 fail.

## Mục tiêu
Mọi số, mọi tệp dữ liệu và mọi gói bên thứ ba đều là đầu vào không tin cậy.

## Bước 1. Miền giá trị (V09)
`parse_score`: regex `[0-9]{1,6}(\.[0-9]{1,4})?` với `re.ASCII`, lượng tử hóa 0,01, trả *phần trăm* (số nguyên); từ chối `NaN`, `Infinity`, `1e999`, chữ số toàn-rộng, `1_0`; so với `max_score` lấy từ DB. `parse_int` có cận cho phân trang.

## Bước 2. Bỏ `pickle` (V08)
Sao lưu JSON: danh sách đối tượng đúng ba khóa `user/assignment/score`, kiểu chặt, ≤ 1 MB, ≤ 5000 mục; nhập vào **một giao dịch** (hoặc tất cả hoặc không), chỉ vào bài của giáo viên đang nhập.

## Bước 3. CSV injection (V14)
`csv_cell`: ô bắt đầu `= + - @ \t \r \n` thì thêm `'`; dùng `csv.writer` để xử lý dấu phẩy/ngoặc kép.

## Bước 4. Phụ thuộc (V15)
`requirements.in` → `pip-compile --generate-hashes` → `requirements.txt`; CI cài với `--require-hashes`; chạy `pip-audit`.

## Lỗi thường gặp
Dùng `float()` rồi so sánh (NaN lọt qua); `pickle` → `json` nhưng không kiểm lược đồ; ghi `'` nhưng vẫn để `\t=`.

## Sản phẩm nộp
`parse_int`, `parse_score`, `load_backup`, `export_csv`, `requirements.txt` có hash, `evidence/lab7/` (kèm `pip_audit_after.txt`); tag `v5`. **Mục báo cáo:** Dữ liệu và chuỗi cung ứng.
