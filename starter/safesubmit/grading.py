from flask import Blueprint, request

from . import services
from .security import require_teacher
from .validators import parse_score, text_block

bp = Blueprint("grading", __name__)


@bp.route("/grade/<int:sid>", methods=["POST"])
def grade(sid):
    require_teacher()
    score = parse_score(request.form["score"])
    services.set_grade(sid, score, text_block(request.form["feedback"]))
    return "graded"
