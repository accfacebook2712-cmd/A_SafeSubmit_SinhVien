# Đặc tả chức năng và ma trận quyền — SafeSubmit

Hệ thống nộp bài và chấm điểm cho lớp học: Python 3.11+, Flask, SQLite, Jinja2. Tài liệu này mô tả **hành vi cần đạt**; yêu cầu bảo mật (SR), abuse case, sổ rủi ro là sản phẩm do nhóm tự viết ở Lab 1.

## Vai trò
`student`, `teacher`, `admin`. Nguyên tắc **mặc định từ chối** (default deny).

## Yêu cầu chức năng
| Mã | Nội dung | Route / lệnh |
|---|---|---|
| FR01 | Đăng ký, đăng nhập, đăng xuất, đặt lại mật khẩu | `/register`, `/login`, `/logout`, `/reset` |
| FR02 | Giáo viên tạo bài tập (tiêu đề, điểm tối đa, mẫu thông báo) | `/assignments`, `/assignments/<id>/notice`, `/notify` |
| FR03 | Sinh viên nộp tệp + ghi chú, tối đa 3 lần mỗi bài | `/submit/<aid>` |
| FR04 | Sinh viên xem bài nộp và nhận xét của mình | `/my`, `/submission/<id>` |
| FR05 | Giáo viên chấm điểm 0..max và nhận xét | `/grade/<id>` |
| FR06 | Tìm theo tên sinh viên (trong lớp của mình) | `/search?q=` |
| FR07 | Tải tệp đã nộp | `/download/<id>` |
| FR08 | Xuất CSV điểm, sao lưu và nhập lại (JSON) | `/export`, `/backup`, `/import` |
| FR09 | Quản trị tài khoản và nhật ký audit | `/admin/users`, `/admin/audit` |

(Ở v0 một số route/lệnh chưa đầy đủ; các lab bổ sung dần. Test trong `starter/tests/` là nguồn xác định hành vi mong đợi.)

## Ma trận quyền đích (v3)
| Hành động | student | teacher (lớp mình) | teacher (lớp khác) | admin |
|---|---|---|---|---|
| Nộp bài | có | không | không | không |
| Xem bài nộp | của mình | có | 404 | không |
| Tải tệp | của mình | có | 404 | không |
| Chấm / xuất / nhập | không | có | 404 | không |
| Tài khoản, audit | không | không | không | có |
| Ẩn danh | 401 mọi route trừ `/login`, `/register`, `/reset` | | | |

Quy ước mã trả về: tài nguyên không thuộc quyền → **404** (không lộ sự tồn tại), thiếu vai trò → **403**, chưa đăng nhập → **401**.
