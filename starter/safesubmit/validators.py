"""Chuẩn hóa NFC trước, rồi mới đối chiếu danh sách trắng."""
import re
import unicodedata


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
    return parse_int(value)                   # V09: khoảng điểm chưa kiểm tra
