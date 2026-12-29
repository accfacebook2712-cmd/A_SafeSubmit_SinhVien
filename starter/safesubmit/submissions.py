from flask import Blueprint, abort, request, send_file, session

from . import services
from .security import require_login
from .config import UPLOADS
from .uploads import resolve_inside
from .validators import ValidationError

bp = Blueprint("submissions", __name__)


def page(body):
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
    return page("<h1>%s</h1><p>%s</p><div>%s</div>"
                % (r["filename"], r["comment"], r["feedback"]))   # V02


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
    q = request.args.get("q", "")
    rows = services.search_by_name(q)
    return page("Results for: " + q + "<br>"
                + "<br>".join("%s - %s" % (r["id"], r["name"]) for r in rows))  # V02
