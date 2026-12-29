import sqlite3

from .config import db_path


def db():
    c = sqlite3.connect(db_path())
    c.row_factory = sqlite3.Row
    return c


def init_db():
    c = db()
    c.executescript("""
    CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY, name TEXT UNIQUE,
                                     pw TEXT, role TEXT);
    CREATE TABLE IF NOT EXISTS assignments(id INTEGER PRIMARY KEY, title TEXT,
                                           max_score INTEGER, tpl TEXT);
    CREATE TABLE IF NOT EXISTS submissions(id INTEGER PRIMARY KEY, aid INTEGER,
        uid INTEGER, filename TEXT, comment TEXT, score INTEGER, feedback TEXT);
    """)
    c.commit()
    c.close()
