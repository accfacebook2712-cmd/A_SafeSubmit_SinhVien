# Lab 4 — Chống tiêm nhiễm: SQLi và XSS (Tuần 4) · phiên bản: v2a → v2

**Sửa:** **V01** (SQLi đăng nhập và tìm kiếm), **V02** (XSS từ ghi chú, nhận xét, tìm kiếm, tên tệp). **Test:** `pytest tests/test_lab4_injection.py` — starter 4 pass / 15 fail.

## Mục tiêu
Tách dữ liệu khỏi mã ở cả hai phía: truy vấn và HTML.

## Bước 1. Tham số hóa mọi truy vấn (V01)
`?` placeholder; `LIKE` dùng `like_escape` + `ESCAPE '\'` để `%` và `_` là ký tự thường. Bảng payload: `' OR '1'='1' --`, `' UNION SELECT 1,2 --`, `a'; DROP TABLE users; --`, `%`, `_`.

## Bước 2. Quyền tối thiểu và không lộ lỗi
Trang lỗi chung (400/401/403/404/405/409/413/429/500), không stack trace; tìm kiếm chỉ trong lớp của giáo viên.

## Bước 3. Mã hóa đầu ra theo ngữ cảnh (V02)
Dùng template Jinja2 autoescape thay cho chuỗi HTML nối; cấm `|safe`.

## Bước 4. Header bảo vệ
CSP không `unsafe-inline`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Cache-Control: no-store`.

## Lỗi thường gặp
Chỉ lọc `<script>` (tránh `<img onerror>`); tham số hóa giá trị nhưng vẫn nối tên cột/`ORDER BY`; quên escape ở trang tìm kiếm phản xạ.

## Sản phẩm nộp
Mã tham số hóa toàn bộ, template Jinja2, header, bảng payload ↔ test, `evidence/lab4/`; tag `v2`. **Mục báo cáo:** Chống tiêm nhiễm.
