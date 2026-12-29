import os

SECRET_KEY = "dev"                            # V11
UPLOADS = "uploads"
MAX_UPLOAD = 2 * 1024 * 1024


def db_path():
    return os.environ.get("SS_DB", "safesubmit.db")
