import os

SECRET_KEY = "dev"                            # V11
UPLOADS = "uploads"


def db_path():
    return os.environ.get("SS_DB", "safesubmit.db")
