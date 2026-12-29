"""SafeSubmit v1 (refactor) - VẪN CÒN LỖ HỔNG, chỉ dùng để học. Không triển khai.
File này chỉ tạo app và đăng ký blueprint; logic nằm trong gói safesubmit/."""
import os

from flask import Flask

from safesubmit import admin, assignments, auth, grading, submissions
from safesubmit.admin import U
from safesubmit.config import SECRET_KEY, UPLOADS, db_path
from safesubmit.db import db, init_db
from safesubmit.submissions import page
from safesubmit.validators import ValidationError

app = Flask(__name__)
app.secret_key = SECRET_KEY
app.register_error_handler(ValidationError, lambda e: (str(e), 400))
DB = db_path()
os.makedirs(UPLOADS, exist_ok=True)

for module in (auth, assignments, submissions, grading, admin):
    app.register_blueprint(module.bp)


if __name__ == "__main__":
    init_db()
    app.run(debug=True)                       # V10
