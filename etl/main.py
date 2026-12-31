"""Load only the six original Atlas files. Run from the project root."""
import csv
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from psycopg import sql

load_dotenv()
folder = Path("data") if Path("data").exists() else Path("/data")
files = dict(magasins=",", produits=",", familles=";", clients=";",
             ventes_2024=";", ventes_2025=",")


def load_file(conn, name, delimiter):
    # Keep identifiers as text so codes and leading zeroes survive import.
    with (folder / f"{name}.csv").open(encoding="utf-8-sig", newline="") as file:
        headers = next(csv.reader(file, delimiter=delimiter))
        columns = ", ".join(f'"{h}" text' for h in headers)
        if not all(h.isidentifier() for h in headers):
            raise ValueError(f"Unexpected CSV header in {name}")
        table = f"atlas_raw.{name}"
        conn.execute(f"""CREATE TABLE IF NOT EXISTS {table}
                         (source_row bigint GENERATED ALWAYS AS IDENTITY, {columns})""")
        # Refresh only this pipeline's raw snapshot. All six loads commit together.
        conn.execute(f"TRUNCATE {table} RESTART IDENTITY")
        names = sql.SQL(", ").join(map(sql.Identifier, headers))
        command = sql.SQL("COPY {} ({}) FROM STDIN WITH (FORMAT csv, DELIMITER {})").format(
            sql.Identifier("atlas_raw", name), names, sql.Literal(delimiter))
        with conn.cursor().copy(command) as copy:
            while chunk := file.read(1024 * 1024):
                copy.write(chunk)
        count = conn.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
        print(f"{table:28} {count:>9,} rows")


if __name__ == "__main__":
    with psycopg.connect(host=os.getenv("DB_HOST", "127.0.0.1"),
                         port=os.getenv("DB_PORT") or os.getenv("POSTGRES_PORT", "5431"),
                         dbname="atlas", user="atlas_user",
                         password=os.getenv("DB_PASSWORD") or os.getenv("POSTGRES_PASSWORD")) as conn:
        conn.execute("CREATE SCHEMA IF NOT EXISTS atlas_raw")
        for name, delimiter in files.items():
            load_file(conn, name, delimiter)
