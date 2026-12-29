# Lab 2 — Thiết kế an toàn và tái cấu trúc (Tuần 2) · phiên bản: v0 → v1 (refactor)

**Sửa:** không sửa lỗi nào; chỉ tách module và thiết kế. **Test:** `pytest tests -k lab2` — 3 test (2 xanh sẵn, `test_lab2_design_documents_present` đỏ cho tới khi có `docs/design.md`, `docs/risk_register.csv`, `SECURE_CODING.md`).

## Mục tiêu
Chuyển tệp đơn `safesubmit_v0.py` thành gói module có ranh giới tin cậy rõ, **chưa đổi hành vi**; mô hình hóa mối đe dọa.

## Bước 1. Nguyên tắc Saltzer–Schroeder
Với mỗi nguyên tắc nêu một chỗ trong v0 vi phạm và cách khắc phục.

## Bước 2. Giảm bề mặt tấn công
Liệt kê route; route nào đổi trạng thái phải là POST (test `mutating_routes_are_post_only`). Thư mục tải lên nằm ngoài `static/`.

## Bước 3. Tách module
`config`, `validators`, `db`, `security`, `uploads`, `dataio`, `services`, blueprint `auth/assignments/submissions/grading/admin`. Giữ test Lab 1 xanh sau mỗi bước nhỏ.

## Bước 4. DFD và ranh giới tin cậy
Vẽ DFD mức 1 với bốn ranh giới tin cậy: **TB1** trình duyệt ↔ máy chủ web (form, query, tệp, tên tệp, JSON sao lưu), **TB2** ứng dụng ↔ SQLite, **TB3** ứng dụng ↔ hệ tệp (thư mục tải lên, tệp xuất/sao lưu), **TB4** CLI quản trị cục bộ ↔ dịch vụ. Đánh dấu dữ liệu không tin cậy đi qua mỗi ranh giới.

## Bước 5. STRIDE
Bảng thành phần × mối đe dọa × biện pháp × lỗi gốc Vxx.

## Bước 6. ARA và ADR
Ghi rủi ro kiến trúc còn lại và ≥ 3 ADR (băm mật khẩu, định dạng sao lưu, khóa đồng thời).

## Lỗi thường gặp
Refactor đồng thời sửa lỗi nên không biết test nào đỏ vì sao; để `uploads/` trong `static/`.

## Sản phẩm nộp
`docs/design.md` (DFD, STRIDE, ADR), `docs/risk_register.csv`, mã đã tách module; tag `v1`. **Mục báo cáo:** Thiết kế và mô hình đe dọa.
