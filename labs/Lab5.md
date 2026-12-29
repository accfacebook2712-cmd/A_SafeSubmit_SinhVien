# Lab 5 — Xác thực, phiên, CSRF, kiểm soát truy cập (Tuần 5) · phiên bản: v2 → v3

**Sửa:** **V03** (MD5), **V05** (IDOR), **V06** (CSRF), **V11** (khóa "dev", cookie không cờ). **Test:** `pytest tests/test_lab5_access.py` — starter 9 pass / 41 fail (gồm ma trận quyền 26 dòng).

## Mục tiêu
Chứng minh *ai* đang nói và *được làm gì*; mặc định từ chối.

## Bước 1. Băm mật khẩu và chính sách (V03)
werkzeug scrypt; mật khẩu 12..128 ký tự, từ chối danh sách phổ biến; thông báo lỗi chung và băm giả để cân bằng thời gian; chặn dò 5 lần/600 s; băm lại md5 cũ khi đăng nhập thành công (di trú).

## Bước 2. Phiên và cấu hình bí mật (V11)
`SECRET_KEY` bắt buộc từ môi trường (≥ 32 ký tự); cookie `HttpOnly`, `SameSite=Lax`, `Secure` mặc định; `session.clear()` khi đăng nhập (chống cố định phiên); nạp lại người dùng từ DB mỗi request (khóa tài khoản có hiệu lực ngay).

## Bước 3. CSRF (V06)
Token trong phiên, trường ẩn trong mọi form, `hmac.compare_digest`; POST thiếu token → 400.

## Bước 4. Kiểm soát truy cập tập trung (V05)
`login_required` (401), `role_required` (403), `get_submission_or_404`: điều kiện sở hữu nằm *trong truy vấn*; không thuộc quyền → 404. Hoàn thiện đủ ma trận ở `docs/requirements.md`.

## Bước 5. Quản trị và audit (FR09)
Tạo/khóa tài khoản, cấp token đặt lại một lần (lưu sha256, hạn 1 giờ), bảng `audit`.

## Lỗi thường gặp
Kiểm tra quyền ở giao diện thay vì máy chủ; trả 403 khiến lộ tồn tại; quên `session.clear()`; token đặt lại lưu thô.

## Sản phẩm nộp
`auth.py`, decorator, `get_submission_or_404`, CSRF, cấu hình phiên, script di trú mật khẩu, `evidence/lab5/`; tag `v3`. **Mục báo cáo:** Xác thực và truy cập.
