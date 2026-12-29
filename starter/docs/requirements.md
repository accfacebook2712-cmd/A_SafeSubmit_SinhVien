
## 1. Tài sản và mục tiêu CIA

Thang điểm: **1 = Thấp, 2 = Trung bình, 3 = Cao** (cùng thang với P và T trong sổ rủi ro).
- **C** (Confidentiality, bí mật): mức độ cần giữ kín.
- **I** (Integrity, toàn vẹn): mức độ cần chống sửa/giả mạo.
- **A** (Availability, sẵn sàng): mức độ cần luôn truy cập được.

| Tài sản | Nằm ở đâu | C | I | A | Tổng |
|---|---|:-:|:-:|:-:|:-:|
| Mật khẩu | bảng `users.pw` | 3 | 3 | 2 | 8 |
| Bài nộp (tệp + comment) | `uploads/`, bảng `submissions` | 3 | 3 | 2 | 8 |
| Điểm và feedback | `submissions.score/feedback` | 2 | 3 | 2 | 7 |
| Khóa phiên / cookie | `app.secret_key`, cookie `session` | 3 | 3 | 1 | 7 |
| Nhật ký | (chưa có trong v0) | 2 | 3 | 1 | 6 |
| CSDL và mã nguồn trên máy chủ | `safesubmit.db`, `*.py` | 3 | 3 | 3 | 9 |

Cột **Tổng** = C + I + A (tối đa 9), dùng để ưu tiên tài sản cần bảo vệ trước.

## 2. Tác nhân
| Tác nhân | Năng lực | Động cơ |
|---|---|---|
| Sinh viên gian lận | Có tài khoản, biết sửa URL/POST | Chép bài, nâng điểm |
| Sinh viên tò mò | Có tài khoản, thử tham số | Xem dữ liệu không thuộc mình |
| Giáo viên khác lớp | Có quyền giáo viên toàn cục (v0 không phân lớp) | Xem/chấm ngoài phạm vi |
| Kẻ ẩn danh | Không tài khoản, gọi được route công khai | Chiếm quyền, phá hoại |
| Admin sai | Quyền cao, thao tác nhầm hoặc bị lừa | Nhập sao lưu hỏng/độc hại |

## 3. Bề mặt tấn công (từ mã thật)
| Route | Phương thức | Xác thực | Đầu vào | Tài sản | Lỗi |
|---|---|---|---|---|---|
| `/register` | POST | Không | name, pw | mật khẩu | V03 |
| `/login` | POST | Không | name, pw | tài khoản, phiên | V01, V11 |
| `/submit/<aid>` | POST | Đăng nhập | file, comment | bài nộp | V04, V07, V12, V13 |
| `/submission/<sid>` | GET | **Không** | sid | bài nộp, feedback | V05, V02 |
| `/grade/<sid>` | POST | Giáo viên | score, feedback | điểm | V06, V09 |
| `/download` | GET | **Không** | name | tệp trên đĩa | V04 |
| `/search` | GET | **Không** | q | tên người dùng | V01, V02 |
| `/export` | GET | Giáo viên | — | điểm | V14 |
| `/import` | POST | Giáo viên | backup | toàn hệ thống | V08 |
| `/notify` | GET | **Không** | tpl | khóa phiên | V16 |
| Cấu hình | — | — | — | khóa phiên | V10, V11 |

