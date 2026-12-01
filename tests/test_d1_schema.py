import sqlite3
import unittest
from pathlib import Path


SCHEMA_PATH = Path(__file__).parents[1] / "migrations" / "d1" / "0001_schema.sql"


class D1SchemaTests(unittest.TestCase):
    def setUp(self):
        self.connection = sqlite3.connect(":memory:")
        self.connection.execute("PRAGMA foreign_keys=ON")
        self.connection.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
        self.connection.executemany(
            "INSERT INTO stores (id, name, created_at) VALUES (?, ?, ?)",
            [("store-a", "Store A", "now"), ("store-b", "Store B", "now")],
        )

    def tearDown(self):
        self.connection.close()

    def test_business_rows_cannot_reference_another_store(self):
        self.connection.execute(
            "INSERT INTO products (store_id, sku, name, created_at) "
            "VALUES ('store-a', 'SKU-1', 'Item', 'now')"
        )

        with self.assertRaises(sqlite3.IntegrityError):
            self.connection.execute(
                "INSERT INTO stock_moves "
                "(store_id, product_id, kind, qty, balance_after, created_at) "
                "VALUES ('store-b', 1, 'opening', 1, 1, 'now')"
            )

    def test_unique_business_keys_are_scoped_to_store(self):
        self.connection.executemany(
            "INSERT INTO products (store_id, sku, name, created_at) "
            "VALUES (?, 'SKU-1', 'Item', 'now')",
            [("store-a",), ("store-b",)],
        )

        counts = self.connection.execute(
            "SELECT COUNT(*) FROM products WHERE sku='SKU-1'"
        ).fetchone()[0]
        self.assertEqual(counts, 2)


if __name__ == "__main__":
    unittest.main()
