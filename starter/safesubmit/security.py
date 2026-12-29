import hashlib
import unicodedata

from flask import abort, session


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
