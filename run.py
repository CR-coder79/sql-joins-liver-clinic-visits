# =============================================================================
# run.py - Build the SQLite database and run every query in queries.sql
# =============================================================================
# What I did: Loaded the CSV file(s) into a local SQLite database using the
#   table definitions in create_tables.sql, then ran each query in
#   queries.sql and saved its result as a CSV in the output folder.
# Why: SQLite needs no server, so anyone can run this with just Python.
#   Run with:  python run.py

import csv
import re
import sqlite3
from pathlib import Path

here = Path(__file__).parent
database = sqlite3.connect(":memory:")

# STEP 1 - Create the tables
database.executescript((here / "create_tables.sql").read_text())

# STEP 2 - Load each CSV into the table with the same name
for csv_file in sorted((here / "data").glob("*.csv")):
    table = csv_file.stem
    with open(csv_file, newline="") as f:
        rows = list(csv.reader(f))
    header, values = rows[0], rows[1:]
    values = [[None if v in ("", "NA") else v for v in row] for row in values]
    placeholders = ", ".join("?" for _ in header)
    database.executemany(f"INSERT INTO {table} ({', '.join(header)}) VALUES ({placeholders})", values)
    print(f"Loaded {len(values)} rows into {table}")

# STEP 3 - Run each query (queries are separated by '-- Query n:' headings)
query_text = (here / "queries.sql").read_text()
queries = re.split(r"(?m)^-- Query (\d+): ", query_text)[1:]
(here / "output").mkdir(exist_ok=True)
for number, body in zip(queries[0::2], queries[1::2]):
    title = body.splitlines()[0].strip()
    sql = "\n".join(body.splitlines()[1:])
    cursor = database.execute(sql)
    columns = [c[0] for c in cursor.description]
    result = cursor.fetchall()
    with open(here / "output" / f"query{int(number):02d}.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(columns)
        writer.writerows(result)
    print(f"\nQuery {number}: {title}")
    print(" | ".join(columns))
    for row in result[:12]:
        print(" | ".join(str(round(v, 2)) if isinstance(v, float) else str(v) for v in row))

# Issues I came across: my first version sent each query's title line to
#   SQLite as well, which caused a syntax error; only the lines after the
#   heading are now run. Empty cells and "NA" in the CSV files had to be turned
#   into NULL, otherwise SQLite stores them as text and averages go wrong.
# How I checked the results: the row counts printed above match the CSV files,
#   and each query result was checked by hand against the raw data for one
#   or two rows.
