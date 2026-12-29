# Lab 3 — Kiểm tra đầu vào, tệp và nhật ký (Tuần 3) · phiên bản: v1 → v2a

**Sửa:** **V16** (`str.format` với mẫu người dùng), **V04** (path traversal ở tải về và tên tệp). **Test:** `pytest tests/test_lab3_input.py` — starter 2 pass / 20 fail.

## Mục tiêu
Biến mọi dữ liệu ngoài thành giá trị đã chuẩn hóa và đã xác thực trước khi dùng.

## Bước 1. `validators.py`
Chuẩn hóa NFC rồi `re.fullmatch` danh sách trắng: `username` (`[A-Za-z0-9._-]{3,64}`), `title`, `text_block`, `parse_int`. Ném `ValidationError(ValueError)`.

## Bước 2. Sửa V16
Thay `tpl.format(user=...)` bằng `string.Template.safe_substitute` (hàm `render_notice`). Payload `{user.__init__.__globals__[app].secret_key}` phải ra chuỗi nguyên văn.

## Bước 3. Sửa V04
`resolve_inside(base, name)`: `resolve()` rồi kiểm `is_relative_to(base)`; chặn `..`, `\`, `/`, NUL. Tên lưu do máy chủ sinh (hoàn thiện ở Lab 6).

## Bước 4. Giới hạn kích thước và làm sạch nhật ký
`log_safe` loại điều khiển/xuống dòng, cắt độ dài; thử đăng nhập thất bại phải được ghi (test `failed_login_logged_and_sanitized`).

## Lỗi thường gặp
Kiểm tra *trước* khi chuẩn hóa (`..%2f`, ký tự Unicode tương thích); dùng `startswith` để so đường dẫn; quên `\\` trên tên tệp kiểu Windows.

## Sản phẩm nộp
`app/validators.py`, sửa V16/V04, test hồi quy (đỏ trên v0, xanh trên v2a), `evidence/lab3/`; tag `v2a`. **Mục báo cáo:** Kiểm tra đầu vào.
