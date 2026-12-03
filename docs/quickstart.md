# 5-Minute Quickstart

Try `go-anything` on the self-contained Python pricing service in [`demo/quickstart/`](../demo/quickstart/)—no external dependencies or private codebase required.

> **Time estimate:** ~5 minutes (assuming Go `1.27.4+`, Python `3.9+`, and `curl` are installed).

---

## 1. Install `go-anything`

> **Prerequisite:** The installer scripts require [Cosign](https://docs.sigstore.dev/cosign/system_config/installation/) by default to verify the release signature. If you do not have Cosign installed, use the **Go toolchain** option below.

**Linux / macOS:**
```bash
curl -fsSL https://raw.githubusercontent.com/mohammedrefaat/go-anything/main/packaging/install.sh | bash
```

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/mohammedrefaat/go-anything/main/packaging/install.ps1 | iex
```

**Or via Go toolchain:**
```bash
go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest
```

Verify installation:
```bash
go-anything version && go-anything doctor
```

---

## 2. Initialize & Analyze the Demo Workspace

Clone the repository (if you haven't already) and copy the fixture to a temporary directory so your clone stays clean:

```bash
git clone https://github.com/mohammedrefaat/go-anything.git
cd go-anything

WORK_DIR=$(mktemp -d)
cp -r demo/quickstart/. "$WORK_DIR/"
cd "$WORK_DIR"
echo "Workspace: $WORK_DIR"

go-anything init --source=python --name=pricing-service .
go-anything analyze --source=python --dir=.
go-anything status --dir=.
```

---

## 3. Record Behavioral Cases from the Original Service

Start the Python baseline service in Terminal 1 (from `$WORK_DIR`):

```bash
PORT=8081 python3 python/app.py
```

Open **Terminal 2** and change to the workspace path printed in Step 2 (`cd <WORK_DIR>`), then record happy-path and error-path (`trap`) cases:

```bash
go-anything record --unit=pricing --kind=happy --url=http://127.0.0.1:8081/health --dir=.
go-anything record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":3}"' --dir=.
go-anything record --unit=pricing --kind=happy --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"GADGET-2\",\"qty\":2,\"coupon\":\"SAVE10\"}"' --dir=.
go-anything record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"WIDGET-1\",\"qty\":0}"' --dir=.
go-anything record --unit=pricing --kind=trap --curl='curl -X POST http://127.0.0.1:8081/quote -H "Content-Type: application/json" -d "{\"sku\":\"UNKNOWN\",\"qty\":1}"' --dir=.
```

Cases are redacted in memory and saved to `.go-anything/cases/pricing.jsonl`.

---

## 4. Choose Your Implementation Workflow

### Path A — Manual Migration

Write or inspect the Go implementation in `go/main.go`, then start it on port `8082`:

```bash
(cd go && PORT=8082 go run .)
```

### Path B — AI-Assisted Migration (MCP)

Register `go-anything` as an MCP server for your coding agent (Claude Code, Cursor, Codex, Gemini, OpenCode):

```bash
go-anything setup
```

Or run `go-anything mcp` over `stdio`. Inside the MCP loop:
- **What `go-anything` does:** Enforces the 10-state machine, redacts secrets, replays cases, and runs quality gates.
- **What the AI agent receives:** Sanitized unit metadata (`inspect_unit`), redacted sample cases, and diff mismatches (`verify_diff`).
- **What the AI agent is allowed to modify:** Only the target Go implementation within the unit's scope.
- **What requires human approval:** `approve`, `promote`, `lift`, `shadow`, and routing cutovers are **CLI-only** and blocked in MCP (`FORBIDDEN`).

> [!IMPORTANT]
> AI-generated Go code is **never** automatically production-ready. Always review diffs, run `go-anything gate`, and perform human sign-off before routing traffic.

---

## 5. Replay & Differential Verification

Run deterministic replay and structural diffing against the Go service:

```bash
go-anything replay --unit=pricing --target=http://127.0.0.1:8082 --dir=.
go-anything diff --unit=pricing --target=http://127.0.0.1:8082 --dir=.
```

Expected output: `PASS: 100% replay matched (5/5 cases)`.

---

## 6. Review Evidence & Safe Next Steps

- Inspect `.go-anything/cases/pricing.jsonl` and `.go-anything/rules.json`.
- For full Go quality gates (`build`, `format`, `vet`, `staticcheck`, `race`, `govulncheck`, `replay`, `error_paths`, `api_compat`), run `go-anything gate --unit=<id> --profile=full`.
- Only after reviewing evidence should a human run `go-anything approve`, `go-anything promote`, and `go-anything lift`.
- Remember: **parity is claimed only for recorded and fuzzed inputs**, never for unobserved execution paths.
