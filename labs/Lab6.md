# Lab 6 — Tệp và đồng thời (Tuần 6) · phiên bản: v3 → v4

**Sửa:** **V07** (TOCTOU), **V13** (tải lên không giới hạn), **V12** (đua giới hạn 3 lần) + khóa lạc quan khi chấm. **Test:** `pytest tests/test_lab6_files.py` — starter 5 pass / 17 fail.

## Mục tiêu
Làm cho "kiểm tra rồi ghi" thành một thao tác không thể xen vào.

## Bước 1. Lưu tệp nguyên tử (V07, V13)
`os.open(..., O_CREAT|O_EXCL|O_NOFOLLOW, 0o600)`; tên lưu = uuid do máy chủ; danh sách trắng đuôi `.pdf .zip .txt .py` + chữ ký đầu tệp (`%PDF-`, `PK\x03\x04`) + `.txt/.py` không nhị phân; ≤ 5 MiB; `check_zip` cấm `..`, đường dẫn tuyệt đối, bom giải nén; lỗi → xóa tệp dở.

## Bước 2. Giới hạn 3 lần nộp (V12)
`BEGIN IMMEDIATE` → đếm → chèn → `COMMIT`; ràng buộc `UNIQUE(aid,uid,attempt_no)` và `CHECK(attempt_no BETWEEN 1 AND 3)` làm lớp phòng thủ thứ hai. Tệp bị từ chối không tiêu tốn lượt.

## Bước 3. Khóa lạc quan khi chấm
Cột `version`; `UPDATE ... WHERE id=? AND version=?`; 0 dòng bị ảnh hưởng → 409.

## Lỗi thường gặp
Đếm ngoài giao dịch; kiểm tra `exists` rồi mới `open('wb')`; giới hạn kích thước chỉ ở tiêu đề `Content-Length`.

## Sản phẩm nộp
`save_upload`, `check_zip`, `add_submission`, khóa lạc quan, test đồng thời (20 luồng, `Barrier`), `evidence/lab6/`; tag `v4`. **Mục báo cáo:** Tệp và đồng thời.
