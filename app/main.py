"""Deliberately vulnerable demo API for the security pipeline portfolio.

DO NOT deploy this anywhere real. Every flaw here is planted on purpose
so a pipeline gate has something to catch.
"""
import sqlite3

from fastapi import FastAPI

from config.settings import AWS_ACCESS_KEY_ID  # noqa: F401  (planted secret lives here)

app = FastAPI(title="vuln-api")
DB_PATH = "demo.db"


def init_db() -> None:
    conn = sqlite3.connect(DB_PATH)
    conn.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, name TEXT, email TEXT)")
    conn.execute("INSERT OR IGNORE INTO users (id, name, email) VALUES (1, 'alice', 'alice@example.com')")
    conn.execute("INSERT OR IGNORE INTO users (id, name, email) VALUES (2, 'bob', 'bob@example.com')")
    conn.commit()
    conn.close()


init_db()


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/users")
def get_user(name: str):
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    # PLANTED FINDING (code / Semgrep): SQL injection via string formatting.
    # Try: /users?name=' OR '1'='1
    query = f"SELECT id, name, email FROM users WHERE name = '{name}'"
    cursor.execute(query)
    rows = cursor.fetchall()
    conn.close()
    return [{"id": r[0], "name": r[1], "email": r[2]} for r in rows]
