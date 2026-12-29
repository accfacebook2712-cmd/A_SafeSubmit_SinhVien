# LAB 2 – THIẾT KẾ AN TOÀN

## 1. Attack Surface Reduction – Giảm bề mặt tấn công

### 1.1. Danh sách endpoint hiện tại

Hệ thống SafeSubmit hiện có 10 endpoint chính:

| STT | Endpoint | Method | Quyền hiện tại |
|---|---|---|---|
| 1 | /register | POST | Công khai |
| 2 | /login | POST | Công khai |
| 3 | /submit/<aid> | POST | Người dùng đã đăng nhập |
| 4 | /submission/<sid> | GET | Công khai |
| 5 | /grade/<sid> | POST | Giảng viên |
| 6 | /download | GET | Công khai |
| 7 | /search | GET | Công khai |
| 8 | /export | GET | Giảng viên |
| 9 | /import | POST | Giảng viên |
| 10 | /notify | GET | Công khai |

### 1.2. Đánh giá bề mặt tấn công

Qua quá trình kiểm tra mã nguồn, phát hiện một số vấn đề:

- Endpoint /submission chưa kiểm tra quyền sở hữu bài nộp.
- Endpoint /download chưa kiểm tra quyền truy cập tệp.
- Endpoint /search cho phép truy cập công khai.
- Endpoint /submit chưa kiểm tra vai trò sinh viên.
- Endpoint /grade có kiểm tra vai trò nhưng chưa có cơ chế CSRF.
- Endpoint /import cần kiểm tra tính an toàn của dữ liệu nhập.
- Endpoint /notify cho phép người dùng cung cấp mẫu thông báo.

### 1.3. Biện pháp giảm bề mặt tấn công

Các biện pháp thiết kế được đề xuất:

1. Chỉ cung cấp các endpoint thực sự cần thiết.
2. Yêu cầu đăng nhập đối với các chức năng liên quan đến dữ liệu người dùng.
3. Kiểm tra vai trò và quyền sở hữu trước khi truy cập tài nguyên.
4. Giới hạn phương thức HTTP phù hợp với từng chức năng.
5. Kiểm tra dữ liệu đầu vào trước khi xử lý.
6. Kiểm soát quyền đọc và ghi đối với cơ sở dữ liệu và thư mục uploads.
7. Không bật chế độ debug trong môi trường triển khai.
8. Chỉ mở các cổng mạng cần thiết.

### 1.4. Kiểm soát chế độ Debug

Trong mã nguồn hiện tại có đoạn:

app.run(debug=True)

Chế độ debug chỉ nên sử dụng trong môi trường phát triển cục bộ.

Khi triển khai chính thức, cần tắt debug để tránh tiết lộ thông tin nội bộ và giảm nguy cơ truy cập trái phép vào công cụ gỡ lỗi.

### 1.5. Nguyên tắc Least Privilege

Hệ thống áp dụng nguyên tắc quyền tối thiểu:

- Sinh viên chỉ được nộp và xem bài nộp thuộc quyền của mình.
- Giảng viên chỉ được thực hiện các chức năng quản lý và chấm điểm được cấp phép.
- Quản trị viên chỉ thực hiện các chức năng quản trị cần thiết.
- Tiến trình ứng dụng chỉ được cấp quyền truy cập tài nguyên cần thiết.
- Người dùng không được tự ý thay đổi vai trò của mình.

### 1.6. Kết luận

Việc giảm bề mặt tấn công giúp hạn chế các điểm truy cập không cần thiết, kiểm soát quyền truy cập và giảm nguy cơ khai thác các chức năng chưa được bảo vệ trong SafeSubmit.

## 2. Data Flow Diagram (DFD) và ranh giới tin cậy

### 2.1. Mục đích

DFD mức 0 mô tả luồng dữ liệu giữa người dùng, các tiến trình xử lý và kho dữ liệu của hệ thống SafeSubmit.

### 2.2. Các thành phần

- Thực thể bên ngoài: Sinh viên và Giảng viên.
- P1: Xác thực và quản lý phiên.
- P2: Nộp bài và tải tệp.
- P3: Chấm điểm và nhận xét.
- P4: Tìm kiếm, xuất và nhập dữ liệu.
- D1: Cơ sở dữ liệu gồm users và submissions.
- D2: Thư mục uploads lưu trữ tệp bài nộp.

### 2.3. Các luồng dữ liệu

- F1: Thông tin đăng nhập.
- F2: Tệp bài nộp và ghi chú.
- F3: Điểm và nhận xét.
- F4: Từ khóa tìm kiếm và tệp nhập.
- F5: Ghi thông tin bài nộp vào cơ sở dữ liệu.
- F6: Đọc và ghi tệp trong thư mục uploads.

### 2.4. Ranh giới tin cậy

Hệ thống xác định ba ranh giới tin cậy:

- TB1: Ranh giới giữa Internet và ứng dụng. Các luồng F1, F2, F3 và F4 đi qua ranh giới này.
- TB2: Ranh giới của ứng dụng SafeSubmit, bao gồm các tiến trình xử lý nghiệp vụ.
- TB3: Ranh giới lưu trữ, bao gồm cơ sở dữ liệu và thư mục uploads.

### 2.5. Nhận xét

Các luồng dữ liệu đi qua ranh giới tin cậy cần được kiểm tra đầu vào, xác thực và phân quyền phù hợp. DFD là cơ sở để xác định các điểm có nguy cơ bị tấn công và thực hiện mô hình hóa mối đe dọa bằng STRIDE.

## 3. Mô hình hóa mối đe dọa bằng STRIDE

### 3.1. Mục đích

STRIDE được sử dụng để xác định các mối đe dọa bảo mật có thể ảnh hưởng đến hệ thống SafeSubmit. Phân tích tập trung vào các tiến trình xử lý, kho dữ liệu và các luồng dữ liệu đi qua ranh giới tin cậy.

### 3.2. Phân tích STRIDE cho luồng F2 – Nộp bài

| Loại | Mối đe dọa | Biện pháp |
|---|---|---|
| S – Spoofing | Nộp bài mạo danh người khác | Phiên an toàn |
| T – Tampering | Thay tên tệp để ghi đè bài người khác | Tên tệp do máy chủ sinh |
| R – Repudiation | Phủ nhận đã nộp bài | Audit log |
| I – Information Disclosure | Tải xuống tệp ngoài thư mục bài nộp | Kiểm tra đường dẫn |
| D – Denial of Service | Tệp quá lớn làm đầy ổ đĩa | Giới hạn kích thước |
| E – Elevation of Privilege | Sinh viên gọi route chấm điểm | Kiểm soát vai trò |

### 3.3. Nhận xét

Qua phân tích STRIDE, hệ thống SafeSubmit có các nguy cơ liên quan đến xác thực, tính toàn vẹn dữ liệu, khả năng truy cập thông tin, tính sẵn sàng và kiểm soát quyền.

Các biện pháp giảm thiểu cần được xem xét ngay từ giai đoạn thiết kế kiến trúc để hạn chế rủi ro trước khi triển khai và kiểm thử.

## 4. PHÂN TÍCH RỦI RO KIẾN TRÚC (ARA)
### 4.1. Attack Resistance – Khả năng chống tấn công

Dựa trên kết quả phân tích STRIDE, hệ thống SafeSubmit tồn tại một số nguy cơ bảo mật cần được xem xét.

| Mối đe dọa | Thiết kế hiện tại | Đánh giá | Biện pháp đề xuất |
|---|---|---|---|
| Truy cập chức năng chấm điểm trái phép | Kiểm tra role teacher | Có kiểm soát vai trò cơ bản | Kiểm tra quyền tại mọi endpoint |
| Truy cập bài nộp của người khác | Chưa kiểm tra quyền sở hữu | Chưa được ngăn chặn | Bổ sung kiểm tra quyền sở hữu |
| Tệp tải lên có tên không an toàn | Sử dụng tên tệp từ người dùng | Chưa được ngăn chặn | Sinh tên tệp ở phía máy chủ |
| SQL Injection | Một số truy vấn sử dụng chuỗi nối | Chưa được ngăn chặn hoàn toàn | Sử dụng truy vấn tham số hóa |
| Tệp tải lên quá lớn | Chưa có giới hạn kích thước | Chưa được ngăn chặn | Giới hạn dung lượng tệp |

Các biện pháp đề xuất cần được triển khai và kiểm thử ở các giai đoạn tiếp theo.

### 4.2. Ambiguity – Sự mơ hồ trong thiết kế

Qua xem xét thiết kế SafeSubmit, một số yêu cầu cần được quy định rõ ràng hơn:

- Phạm vi quyền truy cập bài nộp của sinh viên và giảng viên.
- Quy định giảng viên được phép xem và chấm bài của lớp nào.
- Quy định vị trí lưu trữ và quyền truy cập các tệp bài nộp.
- Quy định quyền thực hiện chức năng nhập và xuất dữ liệu.
- Quy định thời gian lưu trữ thông tin bài nộp và nhật ký hoạt động.

Để giảm sự mơ hồ, cần mô tả rõ vai trò người dùng, quyền truy cập, trách nhiệm của từng module và quy tắc xử lý dữ liệu.

### 4.3. Weakness – Điểm yếu thành phần bên thứ ba

Hệ thống SafeSubmit sử dụng Python và các thư viện bên thứ ba, trong đó có Flask, Werkzeug và Jinja2.

Công cụ pip-audit được sử dụng để kiểm tra các package Python có lỗ hổng bảo mật đã được công bố.

Kết quả kiểm tra:

- Công cụ: pip-audit.
- Phạm vi: Các package trong môi trường Python đang sử dụng.
- Kết quả: Bổ sung sau khi thực hiện kiểm tra thực tế.
- Các package có lỗ hổng: Bổ sung theo kết quả pip-audit.

#### 4.3.1. Nhận xét

Việc kiểm tra thư viện bên thứ ba giúp phát hiện các phiên bản có lỗ hổng bảo mật đã biết. Các thư viện cần được theo dõi và cập nhật phù hợp với yêu cầu tương thích của dự án.

#### 4.3.2. Kết quả kiểm tra pip-audit

Trạng thái: **Chưa xác minh trong gói mã nguồn này.** Cần chạy `pip-audit` trong đúng môi trường Python của dự án và lưu đầu ra tại `evidence/lab2/pip_audit.txt`. Chỉ kết luận về lỗ hổng thư viện sau khi có kết quả thực tế.

## 5. ADR – Bản ghi quyết định kiến trúc

### ADR-001: Lựa chọn ngôn ngữ Python

#### 1. Bối cảnh (Context)

Dự án SafeSubmit cần một ngôn ngữ lập trình phù hợp để phát triển ứng dụng web, dễ bảo trì và hỗ trợ các thư viện bảo mật.

#### 2. Quyết định (Decision)

Nhóm quyết định sử dụng Python làm ngôn ngữ lập trình chính để phát triển SafeSubmit, kết hợp với Flask để xây dựng ứng dụng web.

#### 3. Lý do lựa chọn

- Python có runtime được quản lý.
- Giảm nhiều nhóm lỗi liên quan đến quản lý bộ nhớ.
- Cú pháp dễ đọc, dễ bảo trì.
- Có hệ sinh thái thư viện phong phú.

#### 4. Hệ quả (Consequences)

- Mã nguồn dễ đọc và thuận tiện cho việc phát triển theo module.
- Có thể sử dụng các thư viện hỗ trợ bảo mật.
- Cần quản lý phiên bản Python và các package phụ thuộc.

#### 5. Rủi ro (Risk)

Các thư viện bên thứ ba có thể xuất hiện lỗ hổng bảo mật. Nhóm cần kiểm tra và cập nhật thư viện định kỳ bằng các công cụ như pip-audit.

### ADR-002: Không sử dụng phần mở rộng C tự viết

#### 1. Bối cảnh (Context)

SafeSubmit được phát triển bằng Python. Việc sử dụng các phần mở rộng C tự viết có thể làm tăng độ phức tạp trong quản lý bộ nhớ và bảo trì mã nguồn.

#### 2. Quyết định (Decision)

Nhóm quyết định không sử dụng các phần mở rộng C tự viết trong dự án SafeSubmit.

#### 3. Lý do lựa chọn

- Giữ kiến trúc đơn giản.
- Hạn chế các lỗi liên quan đến quản lý bộ nhớ.
- Giảm độ phức tạp khi kiểm tra và bảo trì mã nguồn.
- Tận dụng runtime được quản lý của Python.

#### 4. Hệ quả (Consequences)

- Mã nguồn thống nhất bằng Python.
- Dễ kiểm tra và rà soát mã nguồn.
- Có thể hạn chế một số lựa chọn tối ưu hiệu năng ở mức thấp.

#### 5. Rủi ro (Risk)

Một số chức năng có thể cần thư viện bên thứ ba để đáp ứng hiệu năng. Nhóm cần lựa chọn thư viện đáng tin cậy và kiểm tra các phụ thuộc trước khi sử dụng.

### ADR-003: Sử dụng SQLite với truy vấn tham số hóa, không dùng ORM

#### 1. Bối cảnh (Context)

Nhóm cần làm việc trực tiếp với câu lệnh SQL để hiểu rõ cách truy vấn dữ liệu và nhận diện các nguy cơ SQL Injection trong quá trình phát triển phần mềm.

#### 2. Quyết định (Decision)

Sử dụng SQLite kết hợp với thư viện sqlite3 và các hàm truy cập dữ liệu được tổ chức trong module db.py.

Không sử dụng ORM trong dự án.

Các câu truy vấn SQL phải sử dụng truy vấn tham số hóa.

#### 3. Lý do lựa chọn

- Có thể quan sát trực tiếp câu lệnh SQL.
- Thuận tiện cho việc học và kiểm tra SQL Injection.
- Tập trung các thao tác cơ sở dữ liệu trong db.py.
- Giúp việc rà soát và bảo trì câu truy vấn dễ dàng hơn.

#### 4. Hệ quả (Consequences)

- Các câu SQL phải đi qua module db.py.
- Mã nguồn dễ kiểm tra và rà soát.
- Nhóm cần tuân thủ thống nhất cách truy vấn tham số hóa.

#### 5. Rủi ro (Risk)

Nếu lập trình viên quên sử dụng truy vấn tham số hóa, hệ thống vẫn có nguy cơ SQL Injection.

Biện pháp kiểm soát: sử dụng công cụ SAST trong Lab 8 để hỗ trợ phát hiện các lỗi liên quan.

## 6. Rủi ro kiến trúc còn lại
- Mất khóa HMAC thì không xác thực được bản sao lưu; lộ khóa thì có thể giả mạo.
- Sao lưu JSON chưa được mã hóa, người đọc được tệp sẽ xem được dữ liệu.
- Các biện pháp trên mới là đề xuất, chưa được cài đặt và kiểm thử.

