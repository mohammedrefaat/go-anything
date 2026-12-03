# Quickstart Demo: Python Pricing Service → Go

This self-contained fixture lets you run the full `go-anything` workflow in ~5 minutes with **zero external dependencies** (Python 3 stdlib + Go stdlib).

## Automated Run

```bash
bash demo/quickstart/run_quickstart.sh
```

## Step-by-Step Manual Walkthrough

```bash
# 1. Copy fixture to a temporary workspace
WORK_DIR=$(mktemp -d)
cp -r demo/quickstart/. "$WORK_DIR/"
cd "$WORK_DIR"
echo "Workspace: $WORK_DIR"

# 2. Initialize & analyze
go-anything init --source=python --name=pricing-service .
go-anything analyze --source=python --dir=.
go-anything status --dir=.

# 3. Start the original Python service (terminal 1)
PORT=8081 python3 python/app.py

# 4. Record behavioral cases (terminal 2 — first run: cd <WORK_DIR printed above>)
go-anything record --unit=pricing --kind=happy --url=http://127.0.0.1:8081/health --dir=.
go-anything record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":3}"' --dir=.
go-anything record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"GADGET-2\",\"qty\":2,\"coupon\":\"SAVE10\"}"' --dir=.
go-anything record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":0}"' --dir=.
go-anything record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"UNKNOWN\",\"qty\":1}"' --dir=.

# 5. Start the ported Go service (terminal 3 — first run: cd <WORK_DIR printed above>)
(cd go && PORT=8082 go run .)

# 6. Replay & differential verification (terminal 2)
go-anything replay --unit=pricing --target=http://127.0.0.1:8082 --dir=.
go-anything diff --unit=pricing --target=http://127.0.0.1:8082 --dir=.
```
