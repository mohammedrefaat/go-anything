# Milestone Roadmap (M0–M7, v1.1 & Upcoming)

All core milestones (**M0–M7**) and **v1.1** releases have been implemented, proven by automated test suites, and verified.

---

## Completed Milestones (M0–M7 & v1.1)

| Milestone | Release | Proving CLI Command(s) | Proving Test File(s) | Scope & Deliverables | Exit Gate Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **M0: Foundation** | `v0.0.x` | [`init`](../cmd/gograft/init.go), [`doctor`](../cmd/gograft/doctor.go), [`status`](../cmd/gograft/status.go), [`template`](../cmd/gograft/template.go) | [`cmd/gograft/cli_test.go`](../cmd/gograft/cli_test.go) | State machine (10 states), atomic I/O, file locks, fail-closed redactor, sandbox, CLI skeleton, ADR-001/002. | ✅ **Passed:** `gograft init` + `doctor` pass with clean validation. |
| **M1: Sandboxed Replay** | `v0.0.x` | [`record`](../cmd/gograft/record.go), [`replay`](../cmd/gograft/replay.go), [`diff`](../cmd/gograft/diff.go) | [`cmd/gograft/e2e_m1_test.go`](../cmd/gograft/e2e_m1_test.go) | Dual-run volatility detection, multi-mode comparator (exact, json, numeric, regex), concurrent replay engine. | ✅ **Passed:** 100% replay across 3 identical consecutive runs. |
| **M2: Front Door & Lift** | `v0.0.x` | [`verify`](../cmd/gograft/verify.go), [`approve`](../cmd/gograft/approve.go), [`promote`](../cmd/gograft/promote.go), [`cutover`](../cmd/gograft/cutover.go), [`lift`](../cmd/gograft/lift.go) | [`cmd/gograft/e2e_m2_test.go`](../cmd/gograft/e2e_m2_test.go), [`cmd/gograft/verify_approve_promote_test.go`](../cmd/gograft/verify_approve_promote_test.go) | Reverse proxy front door, emergency kill-switch (`KILL_SWITCH=1`), fallback monitoring, and `lift` command. | ✅ **Passed:** Full strangler lifecycle on demo CLI & HTTP applications. |
| **M3: Go Source Adapter** | `v0.1.0` | [`modernize`](../cmd/gograft/init.go), [`analyze`](../cmd/gograft/analyze.go) | [`cmd/gograft/modernize_test.go`](../cmd/gograft/modernize_test.go), [`cmd/gograft/dogfood_test.go`](../cmd/gograft/dogfood_test.go) | Go AST analyzer, type resolution, call graph dependency wave planner, `gograft modernize` workflow. | ✅ **Passed:** Real Go service ported with 0 mismatches. |
| **M4: Quality Gate & MCP** | `v0.1.0` | [`gate`](../cmd/gograft/gate.go), [`mcp`](../cmd/gograft/mcp.go) | [`cmd/gograft/m4_acceptance_test.go`](../cmd/gograft/m4_acceptance_test.go), [`cmd/gograft/mcp_test.go`](../cmd/gograft/mcp_test.go) | Multi-check toolchain quality gate runner (`AllChecks` / `FullProfileChecks`), scorecard engine, stdio MCP server (M4 shipped 8; now 14, see [STATUS.md](../STATUS.md)) with payload sanitization. | ✅ **Passed:** Autonomous AI agent ports a complete unit unaided. |
| **M5: Shadow & Capture** | `v0.1.0` | [`shadow`](../cmd/gograft/shadow.go) | [`cmd/gograft/m5_acceptance_test.go`](../cmd/gograft/m5_acceptance_test.go) | Real-time traffic shadowing, bounded pool with overflow counters, idempotent-only GET/HEAD default, capture ingestion. | ✅ **Passed:** Clean shadow log on live traffic + dogfood case study. |
| **M6: Python Adapter** | `v0.2.0` | [`init --source=python`](../cmd/gograft/init.go) | [`cmd/gograft/m6_acceptance_test.go`](../cmd/gograft/m6_acceptance_test.go) | Python source adapter (AST import analysis, pytest discovery, Subprocess, HTTP, C-Shared transports, foreign library wrappers). | ✅ **Passed:** Python CLI and FastAPI HTTP service ported + conformance suite pass. |
| **M7: TypeScript & Freeze** | `v1.0.0` | [`migrate`](../cmd/gograft/migrate.go), [`init --source=typescript`](../cmd/gograft/init.go) | [`cmd/gograft/m7_acceptance_test.go`](../cmd/gograft/m7_acceptance_test.go), [`cmd/gograft/migrate_test.go`](../cmd/gograft/migrate_test.go) | TypeScript/Node adapter (ESM/CommonJS, Jest/Vitest), `schemas/v1/` freeze, `gograft migrate`, `GOVERNANCE.md`. | ✅ **Passed:** Multi-unit open-source project fully lifted with zero fallback traffic. |
| **v1.1: Hot-Path & JS** | `v1.1.0` | [`fuzz`](../cmd/gograft/fuzz.go), [`bench`](../cmd/gograft/bench.go), [`profile`](../cmd/gograft/profile.go), [`bridge`](../cmd/gograft/bridge.go), [`go`](../cmd/gograft/go.go), [`setup`](../cmd/gograft/setup.go) | [`cmd/gograft/go_test.go`](../cmd/gograft/go_test.go), [`cmd/gograft/companion_test.go`](../cmd/gograft/companion_test.go), [`cmd/gograft/setup_test.go`](../cmd/gograft/setup_test.go) | Stdio JSON-RPC sidecars (ADR-005), differential fuzz/bench/profile, `record --from-tests`/`--effects`, 14 MCP tools, multi-tool `setup`, JS adapter, `schemas/v2/`. | ✅ **Passed:** 32/32 commands wired with E2E coverage + real-world Node/Python ports. |
| **v1.1: Gate & Security Hardening** | `v1.1.0` | [`gate`](../cmd/gograft/gate.go), [`mcp`](../cmd/gograft/mcp.go) | [`cmd/gograft/owner_test.go`](../cmd/gograft/owner_test.go), [`cmd/gograft/mcp_test.go`](../cmd/gograft/mcp_test.go), [`cmd/gograft/stubs_guard_test.go`](../cmd/gograft/stubs_guard_test.go) | Canonical owner identity (ADR-007), code-derived docs (`tools/genstatus`), `staticcheck` in `full` gate + v2 evidence (ADR-008), expanded redactor, sandboxed sidecar builds, multi-language `inspect_unit`. | ✅ **Passed:** Full CI (`staticcheck`, `govulncheck`, `-race`, dogfood gate) & drift guards pass. |

---

## Upcoming Releases

Planned security and verification enhancements are tracked in [GOGRAFT_FIX_AND_SECURITY_PLAN.md](GOGRAFT_FIX_AND_SECURITY_PLAN.md):

- **`v1.1.6` (Current — Launch Readiness, Hot-Path & Security Hardening):** Hot-path strangler sidecars, JS adapter, code-derived docs, canonical identity, expanded redactor (`redactor.Detect`), `staticcheck` in `full` gate with v2 evidence, multi-language `inspect_unit`, sandboxed sidecar builds, verified cross-platform installers, self-contained Quickstart fixture, benchmark transparency, and CI supply-chain hardening.
- **`v1.2.0` (Planned — Security Advisory & Audit):** Shared `internal/audit/` engine with type-checked `go/packages` driver, first 8 Go security rules (`GA-SQLI`, `GA-CMDI`, `GA-WEAKRAND`, `GA-BODYLIMIT`, `GA-TLS`, `GA-SERVER`, `GA-SECRET`, `GA-WEAKHASH`), `security` gate check (advisory in `full`, opt-in `--security=enforce`), `gograft audit` CLI (`console`/`json`/`sarif`), read-only MCP `audit_code`, and legacy-tree secret warnings (`gograft audit secrets`).
- **`v1.3.0` (Planned — Security Parity & Enforcement):** Differential security parity (`security_parity` negative-case replay for authn/authz/validation/limits/method/traversal), `security` promoted to **required** in `full` with an evidence schema bump, redacted legacy tree view (`gograft view build`), heuristic `audit agent-config` lint, and release SBOM/`audit --deps`.

---

## Further Reading

- [STATUS.md](../STATUS.md) — Code-derived 32-command & 14-MCP-tool traceability matrix
- [CHANGELOG.md](../CHANGELOG.md) — Release history and upgrade notes
- [Task Plan (v3.1)](<gograft AI Agent Task Plan (v3.1).md>) — Detailed task backlog and dependencies
