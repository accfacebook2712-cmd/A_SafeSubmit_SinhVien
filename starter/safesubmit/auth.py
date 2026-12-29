import logging

from flask import Blueprint, request, session

from . import services
from .security import log_safe
from .validators import ValidationError, username

bp = Blueprint("auth", __name__)
log = logging.getLogger("safesubmit")


@bp.route("/register", methods=["POST"])
def register():
    services.create_user(username(request.form["name"]), request.form["pw"])
    return "ok"


@bp.route("/login", methods=["POST"])
def login():
    name = request.form["name"]
    try:
        row = services.find_user(username(name), request.form["pw"])
    except ValidationError:
        row = None
    if row is None:
        log.warning("login failed user=%s", log_safe(name))
        return "bad credentials", 401
    session["uid"], session["role"], session["name"] = row["id"], row["role"], row["name"]
    return "ok"                               # V11: chưa đặt cờ cookie
