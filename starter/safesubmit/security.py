import hashlib

from flask import abort, session


def hash_password(pw):
    return hashlib.md5(pw.encode()).hexdigest()   # V03


def require_login():
    if "uid" not in session:
        abort(401)


def require_teacher():
    if session.get("role") != "teacher":
        abort(403)                            # V06: chưa có CSRF
