"""Create the database, apply the schema, load all eight tables, and verify.

Verification compares the database against the CSVs directly — expected values
are measured from the source files, never hardcoded — and the script fails
loudly rather than reporting success on a silent mismatch.

Credentials are never handled here. Point --defaults-file at a MySQL option
file containing your [client] user/password, or leave it unset to use the
default ~/.my.cnf lookup. No password is ever passed on a command line.

Usage:
  python scripts/setup/load_and_verify.py --database bazaarflow [--defaults-file my.cnf]
  python scripts/setup/load_and_verify.py --database bazaarflow --verify-only
"""

import argparse
import csv
import os
import subprocess
import sys

MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"

TABLES = ["sellers", "buyers", "models", "units", "listings",
          "interactions", "orders", "price_history"]

# table -> csv file(s); interactions is split for transport only
SOURCES = {t: [f"output/{t}.csv"] for t in TABLES}
SOURCES["interactions"] = [f"output/interactions_part{i}.csv" for i in range(1, 5)]

NULLABLE = [("units", "recovery_value"), ("units", "exit_type"),
            ("units", "exit_date"), ("units", "lot_id"),
            ("listings", "deactivated_at"), ("models", "predecessor_model_id")]


def run_sql(sql, db=None, defaults=None, local_infile=False, quiet=False):
    cmd = [MYSQL]
    if defaults:
        cmd.append(f"--defaults-file={os.path.abspath(defaults)}")
    if local_infile:
        cmd.append("--local-infile=1")
    cmd += ["--batch", "--raw", "--skip-column-names"]
    if db:
        cmd.append(db)
    p = subprocess.run(cmd, input=sql, capture_output=True, text=True)
    if p.returncode != 0:
        if not quiet:
            print("SQL FAILED:", p.stderr.strip()[:2000], file=sys.stderr)
        raise SystemExit(2)
    return p.stdout


def csv_rows(path):
    """Data rows in a CSV (excludes header), counted from bytes."""
    n = 0
    with open(path, "rb") as f:
        while chunk := f.read(1 << 22):
            n += chunk.count(b"\n")
    return n - 1


def csv_nulls(table, column):
    """Blank fields in a column, measured from the source CSV."""
    total = 0
    for path in SOURCES[table]:
        with open(path, newline="", encoding="utf-8") as f:
            r = csv.DictReader(f)
            total += sum(1 for row in r if (row[column] or "") == "")
    return total


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--database", required=True)
    ap.add_argument("--defaults-file", default=None)
    ap.add_argument("--schema", default="sql/schema_understanding/raw_schema.sql")
    ap.add_argument("--verify-only", action="store_true")
    a = ap.parse_args()
    d = a.defaults_file

    if not a.verify_only:
        print(f"creating database `{a.database}` and applying schema")
        run_sql(f"CREATE DATABASE IF NOT EXISTS `{a.database}` "
                f"CHARACTER SET utf8mb4;", defaults=d)
        existing = run_sql("SHOW TABLES;", db=a.database, defaults=d).split()
        if existing:
            print(f"  refusing to overwrite: `{a.database}` already has tables "
                  f"({', '.join(existing[:8])}). Drop them first or use a new name.")
            raise SystemExit(3)
        run_sql(open(a.schema, encoding="utf-8").read(), db=a.database, defaults=d)

        print("loading 8 tables (foreign key checks stay ON)")
        run_sql(open("scripts/setup/load.sql", encoding="utf-8").read(), db=a.database,
                defaults=d, local_infile=True)

    # ---------------------------------------------------------- (a) rows
    ok = True
    print()
    print("(a) ROW COUNTS")
    print(f"    {'table':<15}{'database':>12}{'source CSV':>14}   match")
    for t in TABLES:
        db_n = int(run_sql(f"SELECT COUNT(*) FROM `{t}`;", db=a.database,
                           defaults=d).strip())
        csv_n = sum(csv_rows(p) for p in SOURCES[t])
        good = db_n == csv_n
        ok &= good
        src = f"{csv_n:,}" + (" (4 parts)" if t == "interactions" else "")
        print(f"    {t:<15}{db_n:>12,}{src:>14}   {'OK' if good else 'MISMATCH'}")

    # -------------------------------------------------------- (b) nulls
    print()
    print("(b) NULL COUNTS IN NULLABLE COLUMNS")
    print(f"    {'column':<32}{'database':>10}{'source CSV':>12}   match")
    for t, c in NULLABLE:
        db_n = int(run_sql(f"SELECT SUM(`{c}` IS NULL) FROM `{t}`;",
                           db=a.database, defaults=d).strip() or 0)
        csv_n = csv_nulls(t, c)
        good = db_n == csv_n and db_n > 0
        ok &= good
        print(f"    {t + '.' + c:<32}{db_n:>10,}{csv_n:>12,}   "
              f"{'OK' if good else 'FAILED'}")

    # contamination counter-check: blanks that became '' or a zero-date
    print()
    print("(b2) CONTAMINATION CHECK (every value must be 0)")
    checks = [("units.exit_type = ''", "SELECT COUNT(*) FROM units WHERE exit_type = ''"),
              ("units.lot_id = ''", "SELECT COUNT(*) FROM units WHERE lot_id = ''"),
              ("units.recovery_value = 0",
               "SELECT COUNT(*) FROM units WHERE recovery_value = 0"),
              ("units.exit_date zero-date",
               "SELECT COUNT(*) FROM units WHERE CAST(exit_date AS CHAR) "
               "IN ('0000-00-00','')"),
              ("listings.deactivated_at zero-date",
               "SELECT COUNT(*) FROM listings WHERE CAST(deactivated_at AS CHAR) "
               "IN ('0000-00-00','')"),
              ("models.predecessor_model_id = ''",
               "SELECT COUNT(*) FROM models WHERE predecessor_model_id = ''")]
    for name, q in checks:
        n = int(run_sql(q + ";", db=a.database, defaults=d).strip())
        # recovery_value = 0 is legitimate only if the CSV genuinely holds "0.0"
        good = n == 0 or name.endswith("= 0") and n == _csv_literal_zeros()
        ok &= good
        print(f"    {name:<36}{n:>8,}   {'OK' if good else 'CONTAMINATED'}")

    # ---------------------------------------------- (c) units vs listings
    u = int(run_sql("SELECT COUNT(*) FROM units;", db=a.database, defaults=d))
    l = int(run_sql("SELECT COUNT(*) FROM listings;", db=a.database, defaults=d))
    print()
    print("(c) UNITS vs LISTINGS")
    print(f"    units {u:,}   listings {l:,}   difference {u - l:,}")

    print()
    print("RESULT:", "all checks passed" if ok else "FAILED — do not analyze this data")
    return 0 if ok else 1


def _csv_literal_zeros():
    """Rows where recovery_value is genuinely 0 in the CSV (not blank)."""
    n = 0
    with open("output/units.csv", newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            v = (row["recovery_value"] or "").strip()
            if v and float(v) == 0:
                n += 1
    return n


if __name__ == "__main__":
    raise SystemExit(main())
