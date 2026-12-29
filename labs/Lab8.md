# Lab 8 — SAST, fuzz, DAST, cổng CI (Tuần 8) · phiên bản: v5 → v6

**Sửa:** V10 kiểm chứng ở mức mã nguồn; không thêm lỗi mới. **Test:** `pytest tests/test_lab8_quality.py` — starter 1 pass / 17 fail.

## Mục tiêu
Biến các bài kiểm tra thủ công thành cổng tự động chạy mỗi lần đẩy mã.

## Bước 1. SAST
`ruff check` (E,F,W,B,S) và `bandit -ll -ii`; lưu đầu ra trước/sau.

## Bước 2. Triage mọi phát hiện
`docs/triage.csv`: mỗi phát hiện một kết luận (*thật sự và đã sửa* / *dương tính giả* / *chấp nhận* kèm lý do). Không được để trống.

## Bước 3. Kiểm thử thuộc tính và fuzz
Hypothesis cho `username`, `parse_score`; viết `fuzz/fuzz_validators.py` (100 000 mẫu đột biến, chỉ `ValueError` được phép).

## Bước 4. DAST
Viết `scripts/dast_lite.py`: khởi động app thật và kiểm tiêu đề, truy cập ẩn danh, SQLi. Nếu có OWASP ZAP baseline, chạy thêm và nộp báo cáo.

## Bước 5. Cổng CI
`.github/workflows/ci.yml`: ruff → bandit → pytest → pip-audit; một bước đỏ là chặn hợp nhất.

## Lỗi thường gặp
Tắt cảnh báo bằng `# nosec` mà không ghi lý do; coi `pip-audit` im lặng là an toàn khi chưa ghim phiên bản.

## Sản phẩm nộp
`ci.yml`, `docs/triage.csv`, `fuzz/`, `evidence/lab8/` (bandit, ruff, fuzz, DAST); tag `v6`. **Mục báo cáo:** Kiểm thử an toàn.
