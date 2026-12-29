import uuid
from pathlib import Path

from .config import UPLOADS
from .validators import ValidationError, filename


def resolve_inside(base, name):
    if not name or any(x in name for x in ("..", "/", "\\", "\0")):
        raise ValidationError("đường dẫn không hợp lệ")
    base = Path(base).resolve()
    path = (base / name).resolve()
    if path == base or not path.is_relative_to(base):
        raise ValidationError("đường dẫn không hợp lệ")
    return path


def save_upload(f):
    """Tên lưu do máy chủ sinh, giữ tên gốc đã kiểm tra ở phía sau."""
    stored = uuid.uuid4().hex + "_" + filename(f.filename)
    f.save(resolve_inside(UPLOADS, stored))
    return stored
