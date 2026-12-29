from .db import db
from .security import hash_password
from .uploads import save_upload
from .validators import text_block


def create_user(name, pw):
    c = db()
    c.execute("INSERT INTO users(name,pw,role) VALUES(?,?,?)",
              (name, hash_password(pw), "student"))
    c.commit()


def find_user(name, pw):
    q = "SELECT * FROM users WHERE name='%s' AND pw='%s'" % (
        name, hash_password(pw))              # V01
    return db().execute(q).fetchone()


def add_submission(aid, uid, files, form):
    c = db()
    n = c.execute("SELECT COUNT(*) FROM submissions WHERE aid=? AND uid=?",
                  (aid, uid)).fetchone()[0]
    if n >= 3:                                # V12
        return "limit reached", 429
    f = files["file"]
    comment = text_block(form.get("comment", ""))
    stored = save_upload(f)
    c.execute("INSERT INTO submissions(aid,uid,filename,comment) VALUES(?,?,?,?)",
              (aid, uid, stored, comment))
    c.commit()
    return "saved", 200


def get_submission(sid):
    return db().execute("SELECT * FROM submissions WHERE id=?", (sid,)).fetchone()


def search_by_name(q):
    sql = ("SELECT s.id, u.name FROM submissions s JOIN users u ON s.uid=u.id "
           "WHERE u.name LIKE '%" + q + "%'")  # V01
    return db().execute(sql).fetchall()


def set_grade(sid, score, feedback):
    c = db()
    c.execute("UPDATE submissions SET score=?, feedback=? WHERE id=?",
              (score, feedback, sid))
    c.commit()


def list_scores():
    return db().execute("SELECT u.name, s.score FROM submissions s "
                        "JOIN users u ON s.uid=u.id").fetchall()
