# Abuse case — SafeSubmit v0

Dạng: *Kẻ tấn công X làm Y để đạt Z.*

## 1. Yêu cầu bảo mật (kiểm chứng được)
| ID | Yêu cầu | Cách kiểm chứng | Lỗi |
|---|---|---|---|
| SR01 | Xem/tải bài của người khác trả **404** | SV A gọi `/submission/<id của B>` → 404 | V05 |
| SR02 | Mật khẩu lưu bằng băm chậm có salt, không MD5 | Đọc `users.pw` sau đăng ký | V03 |
| SR03 | Đầu vào `'` ở `/login`, `/search` không đổi logic, không lỗi 500 | `name=' OR '1'='1` → 401 | V01 |
| SR04 | `/download`, `/submit` không thoát khỏi `uploads/` | `name=../x` → 400/404 | V04, V13 |
| SR05 | `/grade` yêu cầu CSRF token | POST thiếu token → 400/403 | V06 |
| SR06 | Điểm nằm trong `0..max_score` | `score=-1`, `99999`, `abc` → 400 | V09 |
| SR07 | Đầu ra HTML được escape | `<script>` hiển thị dạng văn bản | V02 |
| SR08 | `/import` không dùng pickle, nhận định dạng có schema | Tệp pickle → 400 | V08 |
| SR09 | `SECRET_KEY` từ môi trường; cookie HttpOnly/SameSite; `debug=False` | Kiểm tra `Set-Cookie`, cấu hình | V10, V11 |
| SR10 | `/notify` không đánh giá mẫu từ người dùng | `tpl={user.__init__}` không lộ dữ liệu | V16 |
| SR11 | `/download`, `/search`, `/submission` cần đăng nhập | Không cookie → 401 | V05 |
| SR12 | Giới hạn 3 bài/sinh viên không bị vượt khi gửi song song | Test đa luồng | V12 |
| SR13 | Tệp tải lên không ghi đè tệp đã có (kể cả đua) | Hai yêu cầu cùng tên song song | V07 |
| SR14 | Ô CSV bắt đầu bằng `= + - @` bị vô hiệu hóa | Tên `=1+1` xuất ra `'=1+1` | V14 |
| SR15 | Thao tác quan trọng (chấm, nhập, xuất) được ghi log, không ghi mật khẩu | Kiểm tra log sau thao tác | (nhật ký) |

## 2. Abuse case
| ID | Tác nhân | Hành động | Mục đích | Tài sản | CIA | Lỗi | SR |
|---|---|---|---|---|---|---|---|
| AC1 | Sinh viên gian lận | Đổi `/submission/6` thành `/submission/7` | Đọc bài và feedback của bạn cùng lớp để chép | Bài nộp | C | V05 | SR01, SR11 |
| AC2 | Kẻ ẩn danh | Gửi `name=admin' --` tới `/login` | Vượt kiểm tra mật khẩu, vào tài khoản giáo viên | Tài khoản, phiên | C, I | V01 | SR03 |
| AC3 | Sinh viên tò mò | Gọi `/download?name=../safesubmit.db` | Lấy CSDL (băm MD5, điểm) và mã nguồn | CSDL, mã nguồn | C | V04 | SR04, SR11 |
| AC4 | Sinh viên gian lận | Tải lên tệp tên `../safesubmit_v0.py`, hoặc gửi song song hai yêu cầu cùng tên | Ghi đè mã nguồn hoặc bài của người khác | Bài nộp, hệ thống | I | V04, V07, V13 | SR04, SR13 |
| AC5 | Kẻ ẩn danh | Gọi `/notify?tpl={user.__init__.__globals__[app].secret_key}` | Lấy khóa phiên, tự ký cookie `role=teacher` | Khóa phiên | C, I | V16, V11 | SR10, SR09 |
| AC6 | Admin sai / kẻ có quyền giáo viên | Nhập tệp pickle độc hại ở `/import` | Chạy mã tùy ý trên máy chủ, ghi đè điểm/tài khoản | Toàn hệ thống | C, I, A | V08 | SR08 |
| AC7 | Sinh viên gian lận | Chèn `<script>` vào `comment`; giáo viên mở `/submission/<id>` | Đánh cắp cookie phiên giáo viên | Phiên giáo viên | C | V02, V11 | SR07, SR09 |
| AC8 | Kẻ ẩn danh | Dụ giáo viên mở trang có form tự POST tới `/grade/<sid>` với `score=999999` | Sửa điểm trái phép | Điểm | I | V06, V09 | SR05, SR06 |
| AC9 | Sinh viên gian lận | Đăng ký tên `=cmd|' /C calc'!A0`; giáo viên mở CSV xuất bằng Excel | Chạy lệnh trên máy giáo viên | Máy giáo viên | I | V14 | SR14 |
| AC10 | Sinh viên gian lận | Gửi 10 yêu cầu `/submit/1` song song | Vượt giới hạn 3 bài nộp | Bài nộp | I | V12 | SR12 |
| AC11 | Kẻ ẩn danh | Truy cập `/` gây lỗi để mở console Werkzeug (debug) | Thực thi mã trên máy chủ | Hệ thống | C, I, A | V10 | SR09 |

