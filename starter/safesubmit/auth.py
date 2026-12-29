from flask import Blueprint, request, session

from . import services

bp = Blueprint("auth", __name__)


@bp.route("/register", methods=["POST"])
def register():
    services.create_user(request.form["name"], request.form["pw"])
    return "ok"


@bp.route("/login", methods=["POST"])
def login():
    row = services.find_user(request.form["name"], request.form["pw"])
    if row is None:
        return "bad credentials", 401
    session["uid"], session["role"], session["name"] = row["id"], row["role"], row["name"]
    return "ok"                               # V11: chưa đặt cờ cookie
