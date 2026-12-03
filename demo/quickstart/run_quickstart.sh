#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

GO_ANYTHING_BIN="${GO_ANYTHING_BIN:-}"
if [ -z "$GO_ANYTHING_BIN" ]; then
  if command -v go-anything >/dev/null 2>&1; then
    GO_ANYTHING_BIN="go-anything"
  else
    TMP_BIN_DIR="$(mktemp -d)"
    (cd "$REPO_ROOT" && go build -o "${TMP_BIN_DIR}/go-anything" ./cmd/go-anything)
    GO_ANYTHING_BIN="${TMP_BIN_DIR}/go-anything"
  fi
elif [[ "$GO_ANYTHING_BIN" == */* ]]; then
  GO_ANYTHING_BIN="$(cd "$(dirname "$GO_ANYTHING_BIN")" && pwd)/$(basename "$GO_ANYTHING_BIN")"
fi

PYTHON_CMD="python3"
if ! command -v "$PYTHON_CMD" >/dev/null 2>&1; then
  PYTHON_CMD="python"
fi

WORK_DIR="$(mktemp -d)"
PY_PID=""
GO_PID=""

cleanup() {
  if [ -n "$PY_PID" ]; then kill "$PY_PID" >/dev/null 2>&1 || true; fi
  if [ -n "$GO_PID" ]; then kill "$GO_PID" >/dev/null 2>&1 || true; fi
  rm -rf "$WORK_DIR" "${TMP_BIN_DIR:-}"
}
trap cleanup EXIT

cp -r "${SCRIPT_DIR}/." "$WORK_DIR/"
cd "$WORK_DIR"

echo "1. Initializing workspace..."
"$GO_ANYTHING_BIN" init --source=python --name=pricing-service .
"$GO_ANYTHING_BIN" analyze --source=python --dir=.

echo "2. Running Python unit tests..."
(cd python && "$PYTHON_CMD" -m unittest -v test_app.py)

wait_for_service() {
  local name="$1"
  local pid="$2"
  local url="$3"
  for _ in $(seq 1 30); do
    if ! kill -0 "$pid" >/dev/null 2>&1; then
      echo "error: ${name} process (pid ${pid}) exited before becoming ready" >&2
      return 1
    fi
    if curl -fsS "$url" >/dev/null 2>&1; then
      if ! kill -0 "$pid" >/dev/null 2>&1; then
        echo "error: ${name} process (pid ${pid}) exited after readiness check" >&2
        return 1
      fi
      return 0
    fi
    sleep 0.2
  done
  echo "error: ${name} did not become ready at ${url} within 30 attempts" >&2
  return 1
}

echo "3. Starting Python baseline service on port 18081..."
PORT=18081 "$PYTHON_CMD" python/app.py &
PY_PID=$!

wait_for_service "Python baseline service" "$PY_PID" "http://127.0.0.1:18081/health"

echo "4. Recording behavioral cases..."
"$GO_ANYTHING_BIN" record --unit=pricing --kind=happy --url=http://127.0.0.1:18081/health --dir=.
"$GO_ANYTHING_BIN" record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:18081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":3}"' --dir=.
"$GO_ANYTHING_BIN" record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:18081/quote -H "Content-Type: application/json" -d "{\"sku\":\"GADGET-2\",\"qty\":2,\"coupon\":\"SAVE10\"}"' --dir=.
"$GO_ANYTHING_BIN" record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:18081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":0}"' --dir=.
"$GO_ANYTHING_BIN" record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:18081/quote -H "Content-Type: application/json" -d "{\"sku\":\"UNKNOWN\",\"qty\":1}"' --dir=.

echo "5. Building and starting ported Go service on port 18082..."
(cd go && go build -o "${WORK_DIR}/pricing-go" .)
PORT=18082 "${WORK_DIR}/pricing-go" &
GO_PID=$!

wait_for_service "Go service" "$GO_PID" "http://127.0.0.1:18082/health"

echo "6. Replaying & verifying behavioral parity..."
"$GO_ANYTHING_BIN" replay --unit=pricing --target=http://127.0.0.1:18082 --dir=.
"$GO_ANYTHING_BIN" diff --unit=pricing --target=http://127.0.0.1:18082 --dir=.

echo "PASS: Quickstart end-to-end verification succeeded!"
