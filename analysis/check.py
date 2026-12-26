"""Run the portfolio queries locally. Only aggregate results are printed."""
from pathlib import Path
from datetime import date
import sqlite3

from openpyxl import load_workbook


HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "Orders_details.xlsx"
FIELDS = (
    "Order_id",
    "Customer_id",
    "Order_date",
    "Order_amount",
)


def records():
    book = load_workbook(SOURCE, read_only=True, data_only=True)
    try:
        rows = book["Orders"].values
        header = next(rows)
        selected = [header.index(name) for name in FIELDS]
        for row in rows:
            if row[selected[0]] is not None:
                yield tuple(
                    row[k].isoformat() if isinstance(row[k], date) else row[k]
                    for k in selected
                )
    finally:
        book.close()


def main():
    db = sqlite3.connect(":memory:")
    try:
        db.execute("""
            CREATE TABLE orders (
                order_id TEXT,
                customer_id TEXT,
                order_date TEXT,
                amount REAL
            )
        """)
        db.executemany("INSERT INTO orders VALUES (?, ?, ?, ?)", records())
        db.execute("PRAGMA query_only = ON")
        statement = ""
        for line in (HERE / "metrics.sql").read_text(encoding="utf-8").splitlines(True):
            statement += line
            if sqlite3.complete_statement(statement):
                result = db.execute(statement)
                print(" | ".join(col[0] for col in result.description))
                for values in result:
                    print(" | ".join(str(value) for value in values))
                print()
                statement = ""
        if statement.strip():
            raise ValueError("Incomplete query in metrics.sql")
    finally:
        db.close()


if __name__ == "__main__":
    main()
