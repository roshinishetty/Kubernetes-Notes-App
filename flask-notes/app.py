from flask import Flask, request, jsonify

import os
import psycopg2
from psycopg2.extras import RealDictCursor
from pathlib import Path
from flask import Flask, redirect, render_template, request, url_for

app = Flask(__name__)
DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "postgres"),
    "port": os.environ.get("DB_PORT", "5432"),
    "dbname": os.environ.get("DB_NAME", "notes"),
    "user": os.environ.get("DB_USER", "notes"),
    "password": os.environ.get("DB_PASSWORD", "changeme"),
}

def get_db():
    conn = psycopg2.connect(
        **DB_CONFIG, cursor_factory=RealDictCursor)
    return conn


def init_db():
    with get_db() as conn:
        with conn.cursor() as cursor:
            cursor.execute(
                """
                CREATE TABLE IF NOT EXISTS notes (
                    id SERIAL PRIMARY KEY,
                    title TEXT NOT NULL,
                    content TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )


@app.route("/notes", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        title = request.form.get("title", "").strip()
        content = request.form.get("content", "").strip()
        if title and content:
            with get_db() as conn:
                with conn.cursor() as cursor:
                    cursor.execute(
                        "INSERT INTO notes (title, content) VALUES (%s, %s)",
                        (title, content),
                    )
        return redirect(url_for("index"))

    with get_db() as conn:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT id, title, content, created_at FROM notes ORDER BY id DESC"
            )
            notes = cursor.fetchall()

    return render_template("index.html", notes=notes)


@app.post("/notes/<int:note_id>/delete")
def delete_note(note_id):
    with get_db() as conn:
        with conn.cursor() as cursor:
            cursor.execute("DELETE FROM notes WHERE id = %s", (note_id,))
    return redirect(url_for("index"))

@app.route("/health", methods=["GET"])
def check_health():
    try:
        with get_db() as conn:
            with conn.cursor() as cursor:
                cursor.execute("SELECT 1")
                return True
    except Exception as e:
        print(f"Health check failed: {e}")
        return False

@app.route("/search", methods=["GET"])
def search_by_title():
    title_query = request.args.get("title_query")
    with get_db() as conn:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT id, title, content, created_at FROM notes WHERE title ILIKE %s ORDER BY id DESC",
                (f"%{title_query}%",),
            )
            notes = cursor.fetchall()
    return render_template("index.html", notes=notes, title_query=title_query)


init_db()

if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
