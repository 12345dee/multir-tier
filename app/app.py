from flask import Flask, render_template, request, redirect, url_for, flash
import pymysql
import os

app = Flask(__name__)
app.secret_key = "ems_secret_key"

# ── DB CONFIG ── update host when you deploy to AWS
DB_HOST     = os.environ.get("DB_HOST", "localhost")
DB_USER     = os.environ.get("DB_USER", "intel")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "intel123")
DB_NAME     = os.environ.get("DB_NAME", "intel")

def get_db():
    return pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME,
        cursorclass=pymysql.cursors.DictCursor
    )

def init_db():
    conn = get_db()
    with conn.cursor() as cur:
        cur.execute("""
            CREATE TABLE IF NOT EXISTS employees (
                id          INT AUTO_INCREMENT PRIMARY KEY,
                name        VARCHAR(100) NOT NULL,
                email       VARCHAR(100) UNIQUE NOT NULL,
                department  VARCHAR(100) NOT NULL,
                position    VARCHAR(100) NOT NULL,
                salary      DECIMAL(10,2) NOT NULL,
                joined_date DATE NOT NULL
            )
        """)
    conn.commit()
    conn.close()

# ── ROUTES ────────────────────────────────────────────────

@app.route("/")
def index():
    search = request.args.get("search", "")
    conn = get_db()
    with conn.cursor() as cur:
        if search:
            cur.execute("""
                SELECT * FROM employees
                WHERE name LIKE %s OR department LIKE %s OR position LIKE %s
                ORDER BY id DESC
            """, (f"%{search}%", f"%{search}%", f"%{search}%"))
        else:
            cur.execute("SELECT * FROM employees ORDER BY id DESC")
        employees = cur.fetchall()
    conn.close()
    return render_template("index.html", employees=employees, search=search)


@app.route("/add", methods=["GET", "POST"])
def add_employee():
    if request.method == "POST":
        name        = request.form["name"]
        email       = request.form["email"]
        department  = request.form["department"]
        position    = request.form["position"]
        salary      = request.form["salary"]
        joined_date = request.form["joined_date"]
        try:
            conn = get_db()
            with conn.cursor() as cur:
                cur.execute("""
                    INSERT INTO employees (name, email, department, position, salary, joined_date)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, (name, email, department, position, salary, joined_date))
            conn.commit()
            conn.close()
            flash("Employee added successfully!", "success")
            return redirect(url_for("index"))
        except pymysql.err.IntegrityError:
            flash("Email already exists!", "error")
    return render_template("add.html")


@app.route("/edit/<int:id>", methods=["GET", "POST"])
def edit_employee(id):
    conn = get_db()
    if request.method == "POST":
        name        = request.form["name"]
        email       = request.form["email"]
        department  = request.form["department"]
        position    = request.form["position"]
        salary      = request.form["salary"]
        joined_date = request.form["joined_date"]
        with conn.cursor() as cur:
            cur.execute("""
                UPDATE employees
                SET name=%s, email=%s, department=%s, position=%s, salary=%s, joined_date=%s
                WHERE id=%s
            """, (name, email, department, position, salary, joined_date, id))
        conn.commit()
        conn.close()
        flash("Employee updated!", "success")
        return redirect(url_for("index"))

    with conn.cursor() as cur:
        cur.execute("SELECT * FROM employees WHERE id=%s", (id,))
        employee = cur.fetchone()
    conn.close()
    return render_template("edit.html", employee=employee)


@app.route("/delete/<int:id>")
def delete_employee(id):
    conn = get_db()
    with conn.cursor() as cur:
        cur.execute("DELETE FROM employees WHERE id=%s", (id,))
    conn.commit()
    conn.close()
    flash("Employee deleted!", "info")
    return redirect(url_for("index"))


if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000, debug=False)
