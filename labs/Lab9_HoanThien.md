# Tuần 9–10 — Phát hành an toàn, vận hành, hoàn thiện báo cáo · v2.0.0

## Tuần 9
1. **Cấu hình mặc định an toàn (V10).** Không `debug=True` ở bất kỳ nơi nào (`test_v10_no_debug_true_in_source`); khóa từ môi trường; chỉ nghe `127.0.0.1`.
2. **Đóng gói quyền tối thiểu.** `Dockerfile` chạy người dùng không đặc quyền, cài `--require-hashes`, dữ liệu ở `/data`.
3. **CLI vận hành `ssctl`.** `init-db`, `create-user` (mật khẩu qua biến môi trường hoặc `getpass`, không qua đối số), `export` (tệp 0600, không ghi đè), `backup`, `import-backup`, `audit`, `reset-token`. Test: `tests/test_lab9_ops.py`.
4. **Audit và ứng phó.** Sự kiện `login_ok/login_failed/grade/submit/admin_*` trong bảng `audit`; viết một kế hoạch ứng phó ngắn trong `SECURITY.md`.
5. **Kiểm thử chéo.** Hai nhóm đổi bản `v6`, mỗi nhóm viết ≥ 5 khai thác (payload ↔ lỗi) và nộp báo cáo; sửa các lỗi được báo.
6. **Cổng phát hành.** `ruff`, `bandit -ll -ii`, `pytest`, `pip-audit`, `scripts/dast_lite.py` đều xanh.

## Tuần 10
Chỉ số: số lỗi trước/sau, % test xanh, số phát hiện SAST trước/sau, thời gian sửa trung bình. Hồi cứu: lỗi nào sửa sai lần đầu, vì sao. Bảo vệ: mỗi sinh viên giải thích một lỗi từ payload đến dòng sửa.

**Nộp:** tag `v1.0.0` + Docker + `SECURITY.md`; `REPORT.md` và báo cáo theo mẫu `Mau_BaoCao_BTL`; slide; `evidence/lab1..lab8`.
