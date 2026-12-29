import os

from .config import UPLOADS


def file_path(name):
    return os.path.join(UPLOADS, name)        # V04, V13


def save_upload(f):
    path = file_path(f.filename)
    if os.path.exists(path):                  # V07
        return False
    f.save(path)
    return True
