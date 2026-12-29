# Lịch sử thay đổi (bản sinh viên)

## 2.0.0-sv — bản dành cho sinh viên
- Gói chỉ gồm `labs/`, `starter/`, `scripts/`, `WINDOWS.md`; đã loại bỏ lời giải, tài liệu mẫu của giảng viên, LaTeX và PDF.
- Script mặc định làm việc trên `starter/`: `run-all` (chạy test + công cụ nếu có), `collect_evidence` (lưu bằng chứng vào `starter/evidence/` với nhãn `before`/`after`), `setup-windows` (cài `starter/requirements*.txt`).
- Thêm `labs/01_DacTa_ChucNang.md` (đặc tả chức năng và ma trận quyền đích), `starter/requirements-dev.txt`, thư mục trống `starter/docs/`, `starter/evidence/`.
- Bộ test không đổi (cùng nội dung với bản giảng viên). Lưu ý: `starter` có vài test phụ thuộc thời gian/đua nên số "đạt" thỉnh thoảng lệch 1.
