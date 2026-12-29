import hashlib
import sqlite3
import unicodedata

from flask import abort, render_template, session

from .validators import ValidationError

HEADERS = {
    "Content-Security-Policy": ("default-src 'self'; object-src 'none'; base-uri 'none'; "
                                "form-action 'self'; frame-ancestors 'none'"),
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Cache-Control": "no-store",
}

ERRORS = {
    400: "Yêu cầu không hợp lệ.",
    401: "Bạn cần đăng nhập.",
    403: "Bạn không có quyền truy cập.",
    404: "Không tìm thấy.",
    405: "Phương thức không được hỗ trợ.",
    409: "Dữ liệu bị trùng.",
    413: "Dữ liệu gửi lên quá lớn.",
    429: "Bạn gửi quá nhiều yêu cầu.",
    500: "Lỗi máy chủ.",
}


def hash_password(pw):
    return hashlib.md5(pw.encode()).hexdigest()   # V03


def require_login():
    if "uid" not in session:
        abort(401)


def require_teacher():
    if session.get("role") != "teacher":
        abort(403)                            # V06: chưa có CSRF


def log_safe(value, limit=100):
    """Bỏ ký tự điều khiển, xuống dòng và cắt độ dài trước khi ghi log."""
    text = "".join(ch for ch in str(value)
                   if unicodedata.category(ch)[0] != "C"
                   and unicodedata.category(ch) not in ("Zl", "Zp"))
    return text[:limit]


def error_page(code):
    return render_template("error.html", code=code, message=ERRORS[code]), code


def init_protection(bp):
    """Gắn header bảo vệ và trang lỗi chung cho toàn ứng dụng qua blueprint."""

    @bp.after_app_request
    def add_headers(response):
        response.headers.update(HEADERS)
        return response

    def http_error(e):
        body, code = error_page(e.code)
        headers = [h for h in e.get_headers() if h[0].lower() != "content-type"]
        return body, code, headers            # giữ header Allow của lỗi 405

    for code in ERRORS:
        bp.app_errorhandler(code)(http_error)
    bp.app_errorhandler(ValidationError)(lambda e: error_page(400))
    bp.app_errorhandler(sqlite3.IntegrityError)(lambda e: error_page(409))
