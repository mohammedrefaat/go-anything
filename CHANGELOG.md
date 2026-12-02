# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.2.0](https://github.com/mohammedrefaat/go-anything/compare/v1.1.3...v1.2.0) (2026-12-02)


### Features

* **adapters:** implement JavaScript source adapter with conformance tests, fixture, and doctor integration (P3) ([7ccd321](https://github.com/mohammedrefaat/go-anything/commit/7ccd321ba0041eec8be5f3f9020dcdaaee0dffd8))
* add .gitignore, CONTRIBUTING.md, and architectural decision records for sandbox backend and cross-machine coordination ([045f429](https://github.com/mohammedrefaat/go-anything/commit/045f42952b53671cb2572eac0cc616d423344668))
* add CI workflow and dependabot configuration for Go modules and GitHub Actions ([ebe0e5e](https://github.com/mohammedrefaat/go-anything/commit/ebe0e5edfb59541f7bc4049d8086c528dcbb5859))
* add comprehensive documentation for AI agents, security policy, and licensing ([70d4ca4](https://github.com/mohammedrefaat/go-anything/commit/70d4ca42ced8b2296461cfd1e67c2db99b58237f))
* add Git hooks for commit message validation, pre-commit checks, and pre-push verification ([457a221](https://github.com/mohammedrefaat/go-anything/commit/457a221806b4850a9dc94f7872696f7f21f3bd42))
* add Serena configuration and AI agent documentation files ([c8229b3](https://github.com/mohammedrefaat/go-anything/commit/c8229b3e513500e518e1f8cd7970b34489c47dd0))
* add SVG illustration of Gopher transforming chaotic code into modular Go blocks ([b7fadd4](https://github.com/mohammedrefaat/go-anything/commit/b7fadd4448800cb77bf630df76ee6a77d476ee2b))
* add user guide, MCP tools, and adapters for multi-language migration and traffic shadowing ([94d8b1a](https://github.com/mohammedrefaat/go-anything/commit/94d8b1af18c474292ed755fa258684710a58ccee))
* **bridge:** add bridge command with manifest parsing and Go sidecar scaffolding (B2) ([79bd4b9](https://github.com/mohammedrefaat/go-anything/commit/79bd4b920c418a4d2f8f9d7094a2ae418f5634fd))
* **bridge:** implement Python and TypeScript client wrappers with process resilience (B3) ([e852c02](https://github.com/mohammedrefaat/go-anything/commit/e852c020a38e68c7ce14c9ad2bc7fc710865f267))
* **cli:** add bench command with environment reproducibility and percentiles (R2) ([35acc1c](https://github.com/mohammedrefaat/go-anything/commit/35acc1cf5052c549846b2269ae773f907eec17b3))
* **cli:** add companion commands enable, disable, refresh, clean, report, map (B5) ([e8448cc](https://github.com/mohammedrefaat/go-anything/commit/e8448ccb53092741b2a694db28b3ca0e3defb6e1))
* **cli:** add go command hot-path end-to-end orchestrator (B4) ([11f60e8](https://github.com/mohammedrefaat/go-anything/commit/11f60e848faeaf26003dafd6d074c9f74f574796))
* **cli:** add profile command with ranked candidates and purity heuristics (R3) ([b8755f5](https://github.com/mohammedrefaat/go-anything/commit/b8755f5064ace7c027197239c177923343389a4a))
* **cli:** add ProfileExplicit flag and enhance profile precedence logic ([2e022c9](https://github.com/mohammedrefaat/go-anything/commit/2e022c9da7c18c94613bff9f2b0fd5ccbe79f5b2))
* **cli:** expose differential fuzzer via fuzz command (R1) ([0e3f4dd](https://github.com/mohammedrefaat/go-anything/commit/0e3f4ddfd36737c92e425ba564f147f66801c740))
* **cli:** wire analyze, diff, gate, shadow, and cutover commands (H1) ([efce7da](https://github.com/mohammedrefaat/go-anything/commit/efce7daf00217b3969bb61809c9bb8fdcaa59d6d))
* complete all milestones M6 (Python adapter, worker sidecars, v0.2.0) and M7 (TypeScript adapter, schemas v1 freeze, migrate, GOVERNANCE.md, v1.0.0) ([6fa2022](https://github.com/mohammedrefaat/go-anything/commit/6fa2022830925a0581ea14354777e6d5ba87b51d))
* **demo:** add external port [#1](https://github.com/mohammedrefaat/go-anything/issues/1) Node.js REST API service with reproducible benchmarks and results (P1) ([881357a](https://github.com/mohammedrefaat/go-anything/commit/881357a7943f14bf6bf2cd9fbbd3cb4b9c9c9ab0))
* **demo:** add external port [#2](https://github.com/mohammedrefaat/go-anything/issues/2) Python task worker with test-driven cases and reproducible results (P2) ([e68e29d](https://github.com/mohammedrefaat/go-anything/commit/e68e29da0854511d29ca46f12255e83f62b7e603))
* **distribution:** configure GoReleaser Homebrew tap, Scoop bucket, and npm wrapper installer (P5) ([90103ce](https://github.com/mohammedrefaat/go-anything/commit/90103ce654a2c9c00079ec70141e16c22f37b6e2))
* enhance README with project overview, migration strategy, and updated quickstart instructions ([0b843f6](https://github.com/mohammedrefaat/go-anything/commit/0b843f693080fd298eb896267c41d3383b5025dc))
* implement Milestones M0 through M4 (Foundation, MVP, Front Door, Go Adapter, Quality Gate & MCP Server) ([24ca268](https://github.com/mohammedrefaat/go-anything/commit/24ca268be9031d105e8a3ca7a03e68c1f99c6c22))
* initialize project structure and core packages ([ccd1153](https://github.com/mohammedrefaat/go-anything/commit/ccd11532e1c9d52391960da93b0955091e7d5a9d))
* **m5:** implement shadow mode, production capture, release pipeline, and v0.1.0 case study ([fa9068d](https://github.com/mohammedrefaat/go-anything/commit/fa9068d5a7dfd27907e6f250524c4793d91283ac))
* **mcp:** expand MCP tool set to 14 tools with human-only safety guards (M1) ([1466626](https://github.com/mohammedrefaat/go-anything/commit/1466626f6655e564be48b9fb33995efafa155682))
* **recorder:** add record --effects with outbound HTTP and SMTP verification (R5) ([d6cbccb](https://github.com/mohammedrefaat/go-anything/commit/d6cbccbb9b666a914e4c3722f9658f32b5b3b78b))
* **recorder:** add record --from-tests with multi-language hooks and fail-closed redaction (R4) ([0b33e53](https://github.com/mohammedrefaat/go-anything/commit/0b33e53be26dd71c02921787db818b2a9f7aa07c))
* **setup:** implement real setup command for 5 AI agent tools (M2) ([d0d41d2](https://github.com/mohammedrefaat/go-anything/commit/d0d41d240bf5e7e8c4125ec8d2094648b6820d88))
* **templates:** enhance agent guide content with workflow, claim, scorecard, done criteria, and golden tests (M3) ([163e229](https://github.com/mohammedrefaat/go-anything/commit/163e22982ca37c4bdc320405e0c0aca07d6acef2))


### Bug Fixes

* **A1:** resolve module and owner name mismatch to mohammedrefaat ([f1a5637](https://github.com/mohammedrefaat/go-anything/commit/f1a5637e0da017e47339483d87a11ee7d30670b0))
* **A4:** expand redactor detectors and expose Detect API ([755514d](https://github.com/mohammedrefaat/go-anything/commit/755514d499e7b92514372387b067826f5a2f4f3a))
* **A6:** align FullProfileChecks with staticcheck and enforce v2 evidence profile ([9f69131](https://github.com/mohammedrefaat/go-anything/commit/9f691312990e9460195f7bc797e3ccbf624d6c23))
* address PR [#8](https://github.com/mohammedrefaat/go-anything/issues/8) CodeRabbit review findings ([442ad89](https://github.com/mohammedrefaat/go-anything/commit/442ad894cc63007dbb037fcff10dcc98ec36bda6))
* address round 2 CodeRabbit review and CI findings ([5b920f1](https://github.com/mohammedrefaat/go-anything/commit/5b920f16b265a8d02167c4cb10c765d7df3a9a81))
* **ci:** bind release OIDC to tag ref, fix SBOM glob and GOBIN PATH ([3e580de](https://github.com/mohammedrefaat/go-anything/commit/3e580deab505e672741119e34e3a9746f0fb402e))
* **ci:** draft release until attested and pin action CLI to local source ([ffc49d3](https://github.com/mohammedrefaat/go-anything/commit/ffc49d3999a9a8167dcd35ecda13c2737eb68de3))
* **ci:** force tag creation for drafts, propagate fuzz list errors, and key tool cache by Go version ([b66b6f8](https://github.com/mohammedrefaat/go-anything/commit/b66b6f842b552787beddac62999be3b2bb6e08af))
* **ci:** fuzz each target individually and always install requested action CLI version ([1151fe1](https://github.com/mohammedrefaat/go-anything/commit/1151fe10146117c54a7c67cf9a2508176d18e215))
* **ci:** harden release, security, and CI workflows ([8294595](https://github.com/mohammedrefaat/go-anything/commit/8294595f96d07c838e99267ac58f810a4d4e96b7))
* **ci:** harden release, security, and CI workflows ([d14cbc9](https://github.com/mohammedrefaat/go-anything/commit/d14cbc9b1438b13b3299873649d0a4ea99718cb9))
* **ci:** install gate tools in test/dogfood jobs and fix races ([a95ea7b](https://github.com/mohammedrefaat/go-anything/commit/a95ea7bb1d6aa15e04ce082ecab64abe28fba78d))
* **ci:** remove expression from action.yml input description ([6f55bfa](https://github.com/mohammedrefaat/go-anything/commit/6f55bfa14837b657b87c4614ecd1b97a84aac504))
* **ci:** resolve race conditions and Linux test assertions ([92c3724](https://github.com/mohammedrefaat/go-anything/commit/92c37246ee7ed4ec1528038c89011f340e0a9d29))
* **ci:** track .release-please-manifest.json in git ([7e0f234](https://github.com/mohammedrefaat/go-anything/commit/7e0f2341b48599e5b228f54abf5c691127748ab5))
* **cli:** defer MCP and reject full-profile verification until M4 ([5b1a797](https://github.com/mohammedrefaat/go-anything/commit/5b1a797d83a8c189b32ab80d949c773154a1df5d))
* **cli:** read module version from build info ([18d1d46](https://github.com/mohammedrefaat/go-anything/commit/18d1d46a5026a840e148e3c4d2c92de5428a9271))
* detect RFC 1123 date format in volatility detector ([c76f069](https://github.com/mohammedrefaat/go-anything/commit/c76f06966f281be91494316e1f269f1178b41d81))
* harden MCP security and enforce gate evidence requirements ([101b29d](https://github.com/mohammedrefaat/go-anything/commit/101b29d17184ac4143504a34304998f341c64045))
* harden traffic capture, worker HTTP, and migration gates ([11f628b](https://github.com/mohammedrefaat/go-anything/commit/11f628bab96f965093d5441d1b2638ad894080bd))
* **hooks:** unset GIT_DIR in pre-push hook ([ba48d37](https://github.com/mohammedrefaat/go-anything/commit/ba48d3745a4369440f55121f7655a4dd1e6342e0))
* **lint:** resolve staticcheck findings across packages ([24271e2](https://github.com/mohammedrefaat/go-anything/commit/24271e237daff6c09a6cd5ef7a19a944090bacec))
* **mcp:** list multi-language source files in inspect_unit (F9) ([dcdc6ba](https://github.com/mohammedrefaat/go-anything/commit/dcdc6baafc39816b8ff93573cc8d3d5b93f10451))
* Part A — security, gate, redactor, CI, and docs fixes (v2.0.1) ([8c896a2](https://github.com/mohammedrefaat/go-anything/commit/8c896a2463f1183160f4128c78d40ef171ccd305))
* preserve query encoding, reject bad JSON, and honor vuln aliases ([0170e77](https://github.com/mohammedrefaat/go-anything/commit/0170e77169d40a83cf21051a165731ba4ecebb6f))
* **release:** keep GoReleaser releases in draft and reuse existing drafts ([7ad250c](https://github.com/mohammedrefaat/go-anything/commit/7ad250c5d587f8d28601452e670e8c301283c6d5))
* **test:** avoid reverse-DNS lookup in Python test HTTP server on macOS ([3f8c424](https://github.com/mohammedrefaat/go-anything/commit/3f8c424b8e2e95b13315a5bb39a35ba0b0d4c0ba))

## [1.1.0] - 2026-11-29

Minor release introducing hot-path strangler sidecars, end-to-end porting pipeline, differential fuzzing & benchmarking, expanded MCP agent surface, multi-tool configuration, real-world external ports, the JavaScript source adapter, and Part A hardening from `docs/GO_ANYTHING_FIX_AND_SECURITY_PLAN.md`.

### Changed
- **Release Versioning (ADR-009)**: Kept module path `github.com/mohammedrefaat/go-anything` on the `v1.x` release series (`v1.1.0`), with evidence `profile_version` (`"1.1.0"`) and `schema_version: "v2"` (`schemas/v2/`) decoupled from the product release version (ADR-008).
- **Canonical Module & Owner Identity (A1 / F1)**: Standardized module path and repository owner to `mohammedrefaat` (`github.com/mohammedrefaat/go-anything`) across `go.mod`, all imports, packaging, Cosign identity regexes, and docs; recorded ADR-007 and added `TestCanonicalOwnerIdentity` regression guard.
- **Code-Derived Documentation (A2 / F2, F3)**: Extended `tools/genstatus` to generate the 14-tool MCP table and human-only controls into `STATUS.md`, `SECURITY.md`, `CLAUDE.md`, `AGENTS.md`, and `templates/mcp_tools.md`, with `--check` and `TestMCPToolNamesMatchDocs` drift guards; updated `CLAUDE.md`, `AGENTS.md`, `README.md`, and templates to reflect Go 1.27+, all 32 wired commands, and 14 MCP tools.
- **Gate Profiles & Evidence Schema v2 (A6 / F7)**: Added `staticcheck` to `FullProfileChecks()`, introduced `schemas/v2/evidence.schema.json` with `profile_version` (`1.1.0`) and `profile_checks`, and enforced fail-closed validation in `mark_verified` (`internal/state/machine.go`). Recorded ADR-008. **Upgrade note:** Units already `Verified` under the older `full` profile must re-run `gate` before `promote`.
- **Multi-Language `inspect_unit` (A5 / F9)**: Updated `inspect_unit` to discover source files using registered adapter manifests across Go, Python, TypeScript, and JavaScript, capped at 50 files without leaking file contents, wrapped by the MCP sanitizer.
- **Sandboxed Sidecar Builds (A7 / F11)**: Routed hot-path `go build` and `go vet` invocations through `internal/sandbox` with network disabled, `GOFLAGS=-mod=readonly`, `GOTOOLCHAIN=local`, and `GOPROXY=off`, preserving tier-2 platform warnings and documenting offline build prerequisites in `docs/hotpath.md`.

### Added
- **Phase 1: Differential Testing & Effects (R1–R5)**:
  - `fuzz`: Differential fuzzing command with JSON schema `schemas/v2/fuzz.report.schema.json`.
  - `bench`: Comparative latency and memory allocation benchmark command with `schemas/v2/bench.report.schema.json`.
  - `profile`: Profiling and hot-function candidate ranking command with `schemas/v2/profile.report.schema.json`.
  - `record --from-tests`: Test harness interception capturing characterization cases from existing Go, Python, and TypeScript/Jest tests.
  - `record --effects`: Captures outbound network and side-effects with multiset matching (`ModeEffectMultiset`).
- **Phase 2: Hot-Path Strangler Architecture (B1–B5)**:
  - ADR-005: Architecture decision for stdio JSON-RPC strangler sidecar protocol.
  - `bridge`: Generates Go sidecar bridges, IPC servers, and language wrappers.
  - Python & TypeScript wrappers: Resilient stdio process clients with automatic crash recovery, process cleanup, and fallback to original implementations.
  - `go`: Hot-path guided end-to-end orchestrator pipeline (`profile → bridge → go → gate → shadow → human approve`).
  - Companion commands: `enable`, `disable`, `refresh`, `clean`, `report`, `map` with schemas `schemas/v2/report.output.schema.json` and `schemas/v2/map.output.schema.json`.
- **Phase 3: Agent Orchestration Surface (M1–M3)**:
  - Expanded MCP server: 14 tools (`status`, `claim_unit`, `inspect_unit`, `record_cases`, `verify_diff`, `run_gate`, `mark_verified`, `handoff`, `analyze`, `profile`, `bridge`, `hotpath`, `fuzz_bench`, `shadow_status`).
  - Enforced Rule R-1: Automated safety guard `TestMCPDoesNotExposeHumanOnlyTools` preventing human-only verbs (`approve`, `promote`, `lift`, routing changes) from ever appearing in MCP.
  - Real `setup` command: Non-destructive multi-tool configuration for Claude Code, Codex, Cursor, Gemini, and OpenCode with backup preservation (`.bak`), dry-run diffs, and uninstallation.
  - Agent guide templates: Rich instruction generation (`CLAUDE.md`, `AGENTS.md`, `.cursorrules`, `GEMINI.md`) with lifecycle explanations, scorecard reading, claim process, and golden tests.
- **Phase 4: Real-World Ports & Reach (P1–P5)**:
  - External Port #1 (Node.js REST API): Pinned commit `d651fa15cf1b4f2c0ce9e16d4ea244391e6005d5`, 100% case replay match, 1.38x p50 latency speedup, +41.7% throughput (`demo/real-world/node-rest-api`).
  - External Port #2 (Python Worker): Pinned commit `9f1d82acbf267bb894d01b63ef293b6e8281a1a7`, 100% case replay match, 5.69x p50 latency speedup, +472% throughput (`demo/real-world/python-worker`).
  - Dedicated JavaScript source adapter (`adapters/source/javascript`): Implements `adapterkit.LanguageAdapter` and passes full conformance suite (`conformance.RunSuite`).
  - Comprehensive documentation suite: `docs/how-it-works.md`, `docs/faq.md`, `docs/pitfalls.md`, `docs/packaging.md`, `docs/privacy.md`, `docs/real-world.md`, `docs/whole-apps.md`, and static documentation site (`docs/index.html`).
  - Distribution channels: GoReleaser Homebrew tap, Scoop bucket, and npm wrapper package (`packaging/npm`).

### Security
- **CI Enforcement & Supply-Chain Hardening (A3 / F4, F10)**: Restored `.github/workflows/ci.yml` with `staticcheck ./...`, `govulncheck ./...`, `go mod verify`, and dogfood `gate`; pinned all third-party GitHub Actions across workflows by 40-char commit SHA; scoped `release.yml` `id-token: write` and `contents: write` permissions strictly to the signing/release job.
- **Expanded Redactor Coverage (A4 / F8)**: Added detectors for Google API keys (`AIza...`), windowed AWS secret access keys, URL credentials, generic secret assignments, SendGrid, npm, and Twilio tokens; tightened `sk-...` matching; exposed pure `redactor.Detect(string) []Finding` for reuse.
- **Rule R-1 Enforced**: Human-only controls (`approve`, `promote`, `lift`, routing cutovers) are strictly CLI-only.
- **Fail-Closed Core Redaction**: Core-owned in-memory redaction before any disk write.
- **Frozen Contract**: `schemas/v1/` contract remains completely frozen; all new contracts reside in `schemas/v2/`.

## [1.0.1] - 2026-11-23

commands analyze, diff, gate, shadow, cutover are now wired

### Added
- **CLI Commands (Task H1)**: Fully wired handlers for all 5 previously stubbed commands in `cmd/go-anything/`:
  - `analyze`: Static code analysis, dependency wave extraction, and complexity/risk indexing (`--source`, `--json`, `--output`).
  - `diff`: Differential case comparison against target binary or service (`--unit`, `--target`, `--mode`, `--jobs`, `--case`, `--json`).
  - `gate`: Quality gate runner with evidence recording (`--unit`, `--profile`, `--allow-missing-tools`, `--scorecard`, `--json`).
  - `shadow`: Traffic shadow engine controller with subcommands `start`, `status`, `stop` (`--unit`, `--port`, `--sample-rate`, `--json`).
  - `cutover`: Strangler cutover routing and kill switch management with subcommands `plan`, `status`, `kill` (`--unit`, `--json`).
- **Standardized CLI Exit Codes (Task H1)**: Standard exit code semantics documented and enforced across all subcommands: `0` (success), `1` (check/diff failure), `2` (usage error), `3` (internal error).
- **CI Stubs Guard (Task H2)**: Added automated test `TestAllRegisteredCommandsHaveHandlers` in `cmd/go-anything/stubs_guard_test.go` and status verification script `tools/genstatus/main.go` generating `STATUS.md`, integrated into GitHub Actions CI workflow (`.github/workflows/ci.yml`).
- **Documentation Verification (Task H3 & H4)**:
  - Added `docs/install.md` with step-by-step installation guides for Linux, macOS, and Windows.
  - Added prebuilt binary verification via SHA-256 (`checksums.txt`) and keyless Sigstore Cosign verification (`checksums.txt.sigstore.json`).
  - Added programmatic link and anchor verification tests (`TestREADME_LinksAndAnchors`, `TestInstallDoc_LinksAndAnchors`) in `cmd/go-anything/readme_links_test.go`.
- **User Guide Updates (Task H5)**: Expanded `docs/USER_GUIDE.md` Section 4 with comprehensive documentation, flag specifications, example commands, exit codes, and Rule R-1 enforcement for all 5 wired commands.

### Changed
- **CLI Dispatcher (`cmd/go-anything/main.go`)**: Replaced all stub messages ("will be wired in milestone M1-M4") with direct dispatching to concrete handler implementations in `internal/app/`.
- **Discovery Documentation (`docs/V2_DISCOVERY.md`)**: Updated CLI command status tables from `STUBBED` to `WIRED`.
- **README Milestone Roadmap (`README.md`)**: Updated Milestone M0–M7 table linking directly to proving CLI commands and automated tests, added "Known Limitations" section, and updated Quickstart with installation verification.
- **Multilingual Readmes**: Appended canonical English versioning notice to all 10 localized README files (`README.<lang>.md`).

### Fixed
- **Gate behavioral check wiring**: Correctly wired behavioral checks (`replay`, `error_paths`, `api_compat`) into `DefaultGatePort.RunGate`.
- **Nested Unit Paths**: Ensured `os.MkdirAll` recursively creates nested unit directories in `.go-anything/cases/` and `.go-anything/local/`.
- **Flag shorthand collision**: Resolved shorthand conflict on `gate -s` (`--scorecard` bool vs string).

### Security
- **Rule R-1 Strict Boundary**: Enforced that `cutover` does not import `internal/lift` or perform code lift operations. Strangler retirement remains human-governed via `go-anything lift`.
- **Fail-Closed Redaction**: Ensured redaction remains core-owned and applied before writing fixtures to disk.
- **Keyless Sigstore Cosign Verification**: Documented exact certificate identity regex (`^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$`) and OIDC issuer (`https://token.actions.githubusercontent.com`) for all release artifacts.

## [1.0.0] - 2026-11-20

### Added
- Initial release of `go-anything`.
- Strangler-fig migration orchestrator supporting Go, Python, and TypeScript source adapters.
- 10-state unit lifecycle engine with durable file locking.
- In-memory fail-closed secret redaction and dual-run volatility detection.
- Multi-mode case comparator and concurrent deterministic replay engine.
- MCP server interface running over stdio.
