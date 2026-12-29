"""Chuẩn hóa NFC trước, rồi mới đối chiếu danh sách trắng."""
import re
import unicodedata
from pathlib import Path
from string import Template


class ValidationError(ValueError):
    pass


def _check(value, pattern):
    if not isinstance(value, str):
        raise ValidationError("kiểu dữ liệu không hợp lệ")
    value = unicodedata.normalize("NFC", value)
    if not re.fullmatch(pattern, value):
        raise ValidationError("dữ liệu không hợp lệ")
    return value


def username(value):
    return _check(value, r"[A-Za-z0-9._-]{3,64}")


def title(value):
    return _check(value, r"[^\x00-\x1f\x7f]{1,200}")


def text_block(value):
    return _check(value, r"[^\x00-\x08\x0b\x0c\x0e-\x1f\x7f]{0,4000}")


def filename(value):
    value = _check(value, r"\w[\w .()-]{0,99}")
    if ".." in value:
        raise ValidationError("tên tệp không hợp lệ")
    return value


def parse_int(value):
    return int(_check(value, r"-?[0-9]{1,9}"))


def parse_score(value):
    return parse_int(value)                   # V09: khoảng điểm chưa kiểm


def resolve_inside(base, name):
    """V04: trả về đường dẫn nằm bên trong base, nếu không thì từ chối."""
    if not name or name == "." or ".." in name or any(c in name for c in "/\\\0"):
        raise ValidationError("tên tệp không hợp lệ")
    base = Path(base).resolve()
    path = (base / name).resolve()
    if not path.is_relative_to(base):
        raise ValidationError("đường dẫn ra ngoài thư mục")
    return path


def render_notice(tpl, name=""):
    """V16: chỉ thay $name, ngoặc nhọn giữ nguyên là văn bản."""
    return Template(tpl).safe_substitute(name=name)


def log_safe(value, limit=200):
    """Bỏ ký tự điều khiển và xuống dòng, cắt độ dài trước khi ghi log."""
    return "".join(c for c in str(value) if c.isprintable())[:limit]