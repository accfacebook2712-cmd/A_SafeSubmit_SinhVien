# SECURE_CODING.md — Chuẩn lập trình an toàn của nhóm (SafeSubmit)

Tham chiếu: OWASP ASVS 4.0, CWE Top 25, CERT/PEP 8, Flask Security Considerations.

Mỗi quy tắc gồm: **Sai**, **Đúng**, **Kiểm tra**, **Tham chiếu**. Ví dụ lấy từ chính `safesubmit_v0.py`.

---

## Q1. Truy vấn SQL luôn tham số hóa

**Sai:**
```python
q = "SELECT * FROM users WHERE name='%s'" % name
db.execute(q)
```

**Đúng:**
```python
db.execute("SELECT * FROM users WHERE name=?", (name,))

# Với LIKE:
db.execute("SELECT ... WHERE u.name LIKE ?", ("%" + q + "%",))
```

**Kiểm tra:** bandit B608, ruff S608, test chèn `' OR '1'='1`.

**Tham chiếu:** CWE-89, ASVS V5.3.4.

---

## Q2. Băm mật khẩu bằng thuật toán chậm, có salt

**Sai:**
```python
hashlib.md5(pw.encode()).hexdigest()
```

**Đúng:**
```python
from werkzeug.security import generate_password_hash, check_password_hash

stored = generate_password_hash(pw)
ok = check_password_hash(stored, pw)
```

**Kiểm tra:** bandit B324, ruff S324; test đọc cột `pw` không phải chuỗi MD5 32 ký tự hex.

**Tham chiếu:** CWE-916, CWE-759, ASVS V2.4.

---

## Q3. Không hard-code secret; cấu hình phiên an toàn

**Sai:**
```python
app.secret_key = "dev"
```

**Đúng:**
```python
app.secret_key = os.environ["SS_SECRET"]   # ngẫu nhiên, >= 32 byte
app.config.update(
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE="Lax",
    SESSION_COOKIE_SECURE=True,
)
```

**Kiểm tra:** bandit B105, ruff S105; test kiểm tra header `Set-Cookie`.

**Tham chiếu:** CWE-798, ASVS V3.4.

---

## Q4. Không bật debug ngoài môi trường phát triển

**Sai:**
```python
app.run(debug=True)
```

**Đúng:**
```python
app.run(debug=False)   # production: chạy sau WSGI server (gunicorn/waitress)
```

**Kiểm tra:** bandit B201, ruff S201.

**Tham chiếu:** CWE-489, Flask Security Considerations.

---

## Q5. Không deserialize dữ liệu không tin cậy

**Sai:**
```python
data = pickle.loads(request.files["backup"].read())
```

**Đúng:**
```python
try:
    data = json.loads(request.files["backup"].read())
except ValueError:
    abort(400)
validate_schema(data)   # kiểm tra kiểu, khóa, khoảng giá trị
```

**Kiểm tra:** bandit B301/B403, ruff S301; test gửi tệp pickle → 400.

**Tham chiếu:** CWE-502, ASVS V5.5.

---

## Q6. Kiểm tra quyền sở hữu trên mọi đối tượng

**Sai:**
```python
r = db().execute("SELECT * FROM submissions WHERE id=?", (sid,)).fetchone()
```

**Đúng:**
```python
r = db().execute(
    "SELECT * FROM submissions WHERE id=? AND (uid=? OR ?='teacher')",
    (sid, session["uid"], session.get("role")),
).fetchone()
if r is None:
    abort(404)   # không phân biệt "không tồn tại" và "không có quyền"
```

**Kiểm tra:** pytest (SV A đọc bài SV B → 404). Công cụ tĩnh không bắt được lỗi này.

**Tham chiếu:** CWE-639, CWE-862, ASVS V4.2.

---

## Q7. Mọi route nhạy cảm đều yêu cầu đăng nhập và đúng vai trò

**Sai:**
```python
@app.route("/download")
def download():
    ...   # không kiểm tra session
```

**Đúng:**
```python
@app.route("/download")
@login_required
def download():
    ...
```
Mặc định từ chối; chỉ mở công khai những route thật sự cần (ví dụ `/login`).

**Kiểm tra:** pytest gọi không cookie → 401.

**Tham chiếu:** CWE-306, ASVS V4.1.

---

## Q8. Chuẩn hóa tên tệp, giữ tệp trong thư mục cố định

**Sai:**
```python
path = os.path.join(UPLOADS, f.filename)
...
return send_file(os.path.join(UPLOADS, request.args["name"]))
```

**Đúng:**
```python
stored = uuid.uuid4().hex + ext          # ext lấy từ danh sách cho phép
f.save(os.path.join(UPLOADS, stored))
...
return send_from_directory(UPLOADS, stored)   # chặn thoát khỏi thư mục
```
Lưu tên gốc (đã qua `secure_filename`) trong CSDL; đặt `MAX_CONTENT_LENGTH`.

**Kiểm tra:** test `../x`, `..\x`, đường dẫn tuyệt đối.

**Tham chiếu:** CWE-22, CWE-434, ASVS V12.

---

## Q9. Escape mọi đầu ra HTML

**Sai:**
```python
page("<h1>%s</h1>" % r["filename"])
```

**Đúng:**
```python
from markupsafe import escape

page("<h1>%s</h1>" % escape(r["filename"]))
# hoặc dùng render_template (Jinja2 autoescape)
```

**Kiểm tra:** test chèn `<script>alert(1)</script>`, đầu ra phải là `&lt;script&gt;...`.

**Tham chiếu:** CWE-79, ASVS V5.3.3.

---

## Q10. Bảo vệ CSRF cho mọi thao tác thay đổi trạng thái

**Sai:**
```python
@app.route("/grade/<int:sid>", methods=["POST"])
def grade(sid):
    ...   # chỉ dựa vào cookie phiên
```

**Đúng:**
```python
from flask_wtf import CSRFProtect

CSRFProtect(app)   # form phải gửi kèm csrf_token
```
Kết hợp `SESSION_COOKIE_SAMESITE="Lax"`.

**Kiểm tra:** POST thiếu token → 400/403.

**Tham chiếu:** CWE-352, ASVS V4.2.2.

---

## Q11. Không dùng `str.format` với chuỗi do người dùng điều khiển

**Sai:**
```python
tpl = request.args.get("tpl", "Hello {user.name}")
return tpl.format(user=U(session.get("name", "guest")))
```

**Đúng:**
```python
name = session.get("name", "guest")
return "Hello %s" % escape(name)   # mẫu cố định trong mã
```

**Kiểm tra:** test `tpl={user.__init__.__globals__}` không lộ dữ liệu.

**Tham chiếu:** CWE-134, CWE-1336.

---

## Q12. Kiểm tra đầu vào ở biên theo danh sách cho phép

**Sai:**
```python
score = int(request.form["score"])   # không bắt lỗi, không kiểm tra khoảng
```

**Đúng:**
```python
try:
    score = int(request.form["score"])
except ValueError:
    abort(400)
if not 0 <= score <= max_score:
    abort(400)
```
Khi xuất CSV, vô hiệu hóa ô bắt đầu bằng `=`, `+`, `-`, `@`:
```python
def csv_safe(v):
    s = str(v)
    return "'" + s if s[:1] in ("=", "+", "-", "@") else s
```

**Kiểm tra:** hypothesis (sinh đầu vào ngẫu nhiên), pytest các giá trị biên.

**Tham chiếu:** CWE-20, CWE-1236, ASVS V5.1.

---

## Q13. Thao tác "kiểm tra rồi dùng" phải nguyên tử

**Sai:**
```python
if os.path.exists(path):
    return "exists", 409
f.save(path)
```

**Đúng:**
```python
try:
    fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
except FileExistsError:
    return "exists", 409
```
Với giới hạn số bài nộp, dùng ràng buộc `UNIQUE` hoặc giao dịch:
```python
c.execute("BEGIN IMMEDIATE")   # khóa ghi trước khi đếm và chèn
```

**Kiểm tra:** test gửi 10 yêu cầu song song.

**Tham chiếu:** CWE-367, CWE-362.

---

## Q14. Mã sạch và có tự động kiểm tra

**Sai:**
```python
import csv, hashlib, io, os, pickle, sqlite3   # một dòng, có import không dùng
```

**Đúng:**
```python
import hashlib
import os
import sqlite3
```
Mỗi import một dòng, bỏ import thừa, dòng không quá 88 ký tự.

**Kiểm tra:** chạy trước mỗi commit:
```bash
ruff check --select E,F,B,S .
bandit -r .
```

**Tham chiếu:** PEP 8, SEI CERT.
