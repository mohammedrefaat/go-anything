# Milestone Roadmap (M0–M7, v1.1 & Upcoming)

All core milestones (**M0–M7**) and **v1.1** releases have been implemented, proven by automated test suites, and verified.

---

## Completed Milestones (M0–M7 & v1.1)

| Milestone | Release | Proving CLI Command(s) | Proving Test File(s) | Scope & Deliverables | Exit Gate Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **M0: Foundation** | `v0.0.x` | [`init`](../cmd/go-anything/init.go), [`doctor`](../cmd/go-anything/doctor.go), [`status`](../cmd/go-anything/status.go), [`template`](../cmd/go-anything/template.go) | [`cmd/go-anything/cli_test.go`](../cmd/go-anything/cli_test.go) | State machine (10 states), atomic I/O, file locks, fail-closed redactor, sandbox, CLI skeleton, ADR-001/002. | ✅ **Passed:** `go-anything init` + `doctor` pass with clean validation. |
| **M1: Sandboxed Replay** | `v0.0.x` | [`record`](../cmd/go-anything/record.go), [`replay`](../cmd/go-anything/replay.go), [`diff`](../cmd/go-anything/diff.go) | [`cmd/go-anything/e2e_m1_test.go`](../cmd/go-anything/e2e_m1_test.go) | Dual-run volatility detection, multi-mode comparator (exact, json, numeric, regex), concurrent replay engine. | ✅ **Passed:** 100% replay across 3 identical consecutive runs. |
| **M2: Front Door & Lift** | `v0.0.x` | [`verify`](../cmd/go-anything/verify.go), [`approve`](../cmd/go-anything/approve.go), [`promote`](../cmd/go-anything/promote.go), [`cutover`](../cmd/go-anything/cutover.go), [`lift`](../cmd/go-anything/lift.go) | [`cmd/go-anything/e2e_m2_test.go`](../cmd/go-anything/e2e_m2_test.go), [`cmd/go-anything/verify_approve_promote_test.go`](../cmd/go-anything/verify_approve_promote_test.go) | Reverse proxy front door, emergency kill-switch (`KILL_SWITCH=1`), fallback monitoring, and `lift` command. | ✅ **Passed:** Full strangler lifecycle on demo CLI & HTTP applications. |
| **M3: Go Source Adapter** | `v0.1.0` | [`modernize`](../cmd/go-anything/init.go), [`analyze`](../cmd/go-anything/analyze.go) | [`cmd/go-anything/modernize_test.go`](../cmd/go-anything/modernize_test.go), [`cmd/go-anything/dogfood_test.go`](../cmd/go-anything/dogfood_test.go) | Go AST analyzer, type resolution, call graph dependency wave planner, `go-anything modernize` workflow. | ✅ **Passed:** Real Go service ported with 0 mismatches. |
| **M4: Quality Gate & MCP** | `v0.1.0` | [`gate`](../cmd/go-anything/gate.go), [`mcp`](../cmd/go-anything/mcp.go) | [`cmd/go-anything/m4_acceptance_test.go`](../cmd/go-anything/m4_acceptance_test.go), [`cmd/go-anything/mcp_test.go`](../cmd/go-anything/mcp_test.go) | Multi-check toolchain quality gate runner (`AllChecks` / `FullProfileChecks`), scorecard engine, stdio MCP server (M4 shipped 8; now 14, see [STATUS.md](../STATUS.md)) with payload sanitization. | ✅ **Passed:** Autonomous AI agent ports a complete unit unaided. |
| **M5: Shadow & Capture** | `v0.1.0` | [`shadow`](../cmd/go-anything/shadow.go) | [`cmd/go-anything/m5_acceptance_test.go`](../cmd/go-anything/m5_acceptance_test.go) | Real-time traffic shadowing, bounded pool with overflow counters, idempotent-only GET/HEAD default, capture ingestion. | ✅ **Passed:** Clean shadow log on live traffic + dogfood case study. |
| **M6: Python Adapter** | `v0.2.0` | [`init --source=python`](../cmd/go-anything/init.go) | [`cmd/go-anything/m6_acceptance_test.go`](../cmd/go-anything/m6_acceptance_test.go) | Python source adapter (AST import analysis, pytest discovery, Subprocess, HTTP, C-Shared transports, foreign library wrappers). | ✅ **Passed:** Python CLI and FastAPI HTTP service ported + conformance suite pass. |
| **M7: TypeScript & Freeze** | `v1.0.0` | [`migrate`](../cmd/go-anything/migrate.go), [`init --source=typescript`](../cmd/go-anything/init.go) | [`cmd/go-anything/m7_acceptance_test.go`](../cmd/go-anything/m7_acceptance_test.go), [`cmd/go-anything/migrate_test.go`](../cmd/go-anything/migrate_test.go) | TypeScript/Node adapter (ESM/CommonJS, Jest/Vitest), `schemas/v1/` freeze, `go-anything migrate`, `GOVERNANCE.md`. | ✅ **Passed:** Multi-unit open-source project fully lifted with zero fallback traffic. |
| **v1.1: Hot-Path & JS** | `v1.1.0` | [`fuzz`](../cmd/go-anything/fuzz.go), [`bench`](../cmd/go-anything/bench.go), [`profile`](../cmd/go-anything/profile.go), [`bridge`](../cmd/go-anything/bridge.go), [`go`](../cmd/go-anything/go.go), [`setup`](../cmd/go-anything/setup.go) | [`cmd/go-anything/go_test.go`](../cmd/go-anything/go_test.go), [`cmd/go-anything/companion_test.go`](../cmd/go-anything/companion_test.go), [`cmd/go-anything/setup_test.go`](../cmd/go-anything/setup_test.go) | Stdio JSON-RPC sidecars (ADR-005), differential fuzz/bench/profile, `record --from-tests`/`--effects`, 14 MCP tools, multi-tool `setup`, JS adapter, `schemas/v2/`. | ✅ **Passed:** 32/32 commands wired with E2E coverage + real-world Node/Python ports. |
| **v1.1: Gate & Security Hardening** | `v1.1.0` | [`gate`](../cmd/go-anything/gate.go), [`mcp`](../cmd/go-anything/mcp.go) | [`cmd/go-anything/owner_test.go`](../cmd/go-anything/owner_test.go), [`cmd/go-anything/mcp_test.go`](../cmd/go-anything/mcp_test.go), [`cmd/go-anything/stubs_guard_test.go`](../cmd/go-anything/stubs_guard_test.go) | Canonical owner identity (ADR-007), code-derived docs (`tools/genstatus`), `staticcheck` in `full` gate + v2 evidence (ADR-008), expanded redactor, sandboxed sidecar builds, multi-language `inspect_unit`. | ✅ **Passed:** Full CI (`staticcheck`, `govulncheck`, `-race`, dogfood gate) & drift guards pass. |

---

## Upcoming Releases

Planned security and verification enhancements are tracked in [GO_ANYTHING_FIX_AND_SECURITY_PLAN.md](GO_ANYTHING_FIX_AND_SECURITY_PLAN.md):

- **`v1.1.6` (Current — Launch Readiness, Hot-Path & Security Hardening):** Hot-path strangler sidecars, JS adapter, code-derived docs, canonical identity, expanded redactor (`redactor.Detect`), `staticcheck` in `full` gate with v2 evidence, multi-language `inspect_unit`, sandboxed sidecar builds, verified cross-platform installers, self-contained Quickstart fixture, benchmark transparency, and CI supply-chain hardening.
- **`v1.2.0` (Planned — Security Advisory & Audit):** Shared `internal/audit/` engine with type-checked `go/packages` driver, first 8 Go security rules (`GA-SQLI`, `GA-CMDI`, `GA-WEAKRAND`, `GA-BODYLIMIT`, `GA-TLS`, `GA-SERVER`, `GA-SECRET`, `GA-WEAKHASH`), `security` gate check (advisory in `full`, opt-in `--security=enforce`), `go-anything audit` CLI (`console`/`json`/`sarif`), read-only MCP `audit_code`, and legacy-tree secret warnings (`go-anything audit secrets`).
- **`v1.3.0` (Planned — Security Parity & Enforcement):** Differential security parity (`security_parity` negative-case replay for authn/authz/validation/limits/method/traversal), `security` promoted to **required** in `full` with an evidence schema bump, redacted legacy tree view (`go-anything view build`), heuristic `audit agent-config` lint, and release SBOM/`audit --deps`.

---

## Further Reading

- [STATUS.md](../STATUS.md) — Code-derived 32-command & 14-MCP-tool traceability matrix
- [CHANGELOG.md](../CHANGELOG.md) — Release history and upgrade notes
- [Task Plan (v3.1)](<go-anything AI Agent Task Plan (v3.1).md>) — Detailed task backlog and dependencies
