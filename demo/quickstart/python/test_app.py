import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from app import compute_quote


class TestPricingService(unittest.TestCase):
    def test_valid_quote(self):
        status, body = compute_quote({"sku": "WIDGET-1", "qty": 3})
        self.assertEqual(status, 200)
        self.assertEqual(body["total_cents"], 4500)
        self.assertEqual(body["discount_cents"], 0)

    def test_coupon_discount(self):
        status, body = compute_quote({"sku": "GADGET-2", "qty": 2, "coupon": "SAVE10"})
        self.assertEqual(status, 200)
        self.assertEqual(body["discount_cents"], 840)
        self.assertEqual(body["total_cents"], 7560)

    def test_invalid_qty_trap(self):
        status, body = compute_quote({"sku": "WIDGET-1", "qty": 0})
        self.assertEqual(status, 400)
        self.assertEqual(body["error"], "qty must be a positive integer")

    def test_unknown_sku_trap(self):
        status, body = compute_quote({"sku": "UNKNOWN", "qty": 1})
        self.assertEqual(status, 404)
        self.assertEqual(body["error"], "unknown sku: UNKNOWN")


if __name__ == "__main__":
    unittest.main()
