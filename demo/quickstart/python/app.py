"""Minimal deterministic Python HTTP service for the go-anything Quickstart."""

import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CATALOG = {
    "WIDGET-1": 1500,
    "GADGET-2": 4200,
}


def compute_quote(payload: dict) -> tuple[int, dict]:
    if not isinstance(payload, dict):
        return 400, {"error": "request body must be a JSON object"}

    sku = payload.get("sku")
    qty = payload.get("qty")
    coupon = payload.get("coupon", "")

    if not isinstance(sku, str) or not sku.strip():
        return 400, {"error": "sku is required"}
    if sku not in CATALOG:
        return 404, {"error": f"unknown sku: {sku}"}
    if isinstance(qty, bool) or not isinstance(qty, int) or qty <= 0:
        return 400, {"error": "qty must be a positive integer"}

    unit_price = CATALOG[sku]
    subtotal = unit_price * qty
    discount = subtotal // 10 if coupon == "SAVE10" else 0
    total = subtotal - discount

    return 200, {
        "sku": sku,
        "qty": qty,
        "unit_price_cents": unit_price,
        "discount_cents": discount,
        "total_cents": total,
    }


class QuickstartHandler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):  # noqa: A002
        return

    def _send_json(self, status: int, body: dict) -> None:
        encoded = json.dumps(body, separators=(",", ":")).encode("utf-8")
        self.send_response_only(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(encoded)))
        self.end_headers()
        self.wfile.write(encoded)

    def do_GET(self):  # noqa: N802
        if self.path == "/health":
            self._send_json(200, {"status": "ok", "service": "pricing-service"})
            return
        self._send_json(404, {"error": "not found"})

    def do_POST(self):  # noqa: N802
        if self.path != "/quote":
            self._send_json(404, {"error": "not found"})
            return
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length)
        try:
            payload = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            self._send_json(400, {"error": "invalid json"})
            return
        status, body = compute_quote(payload)
        self._send_json(status, body)


def main() -> None:
    port = int(os.environ.get("PORT", "8081"))
    server = ThreadingHTTPServer(("127.0.0.1", port), QuickstartHandler)
    print(f"Python pricing-service listening on http://127.0.0.1:{port}", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    sys.exit(main())
