from flask import Blueprint, abort, render_template, request, send_file, session

from . import services
from .security import init_protection, require_login, require_teacher
from .config import UPLOADS
from .uploads import resolve_inside
from .validators import ValidationError

bp = Blueprint("submissions", __name__, template_folder="templates")
init_protection(bp)                           # header và trang lỗi cho toàn app


def page(body):
    """safesubmit_v0.py còn import tên này; các route đã chuyển sang template."""
    return "<html><body>" + body + "</body></html>"


@bp.route("/submit/<int:aid>", methods=["POST"])
def submit(aid):
    require_login()
    return services.add_submission(aid, session["uid"], request.files, request.form)


@bp.route("/submission/<int:sid>")
def view(sid):
    r = services.get_submission(sid)
    if r is None:
        abort(404)                            # V05
    return render_template("submission.html", s=r)


@bp.route("/download")
def download():
    try:
        path = resolve_inside(UPLOADS, request.args.get("name", ""))
    except ValidationError:
        abort(404)
    if not path.is_file():
        abort(404)
    return send_file(path, as_attachment=True)


@bp.route("/search")
def search():
    require_teacher()
    q = request.args.get("q", "")
    rows = services.search_by_name(q)
    return render_template("search.html", q=q, rows=rows)