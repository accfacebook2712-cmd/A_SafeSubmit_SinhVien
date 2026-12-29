from string import Template

from flask import Blueprint, Response, request, session

from . import services
from .dataio import load_backup, scores_to_csv
from .security import require_teacher

bp = Blueprint("admin", __name__)


class U:
    def __init__(self, name):
        self.name = name


def render_notice(tpl, name):
    return Template(tpl).safe_substitute(name=name)


@bp.route("/export")
def export():
    require_teacher()
    return Response(scores_to_csv(services.list_scores()), mimetype="text/csv")


@bp.route("/import", methods=["POST"])
def import_backup():
    require_teacher()
    data = load_backup(request.files["backup"].read())
    return "imported %d items" % len(data)


@bp.route("/notify")
def notify():
    tpl = request.args.get("tpl", "Hello $name")
    return Response(render_notice(tpl, session.get("name", "guest")), mimetype="text/plain")
