# Go Anything — Launch Readiness Audit (Target: v1.1.4)

**Audit Date:** 2026-12-02  
**Repository:** `github.com/mohammedrefaat/go-anything`  
**Baseline Tag / Release:** `v1.1.3` (published 2026-12-02T14:57:33Z)  
**Target Release:** `v1.1.4`  
**Go Toolchain:** `go1.27.4` (`go.mod`)

---

## Executive Summary

The core `go-anything` engine, CLI (32/32 wired commands), MCP server (14 tools), and Go test suite (**1,083 tests across 59 packages**, `go vet ./...` clean) are in strong shape. However, **release installation reliability, documentation consistency, and first-time user onboarding** have several **P0 blockers** that would cause new users to hit 404 errors, silent verification skips, or confusing version mismatches during a public launch.

---

## Baseline Verification

| Check | Command | Result | Notes |
| :--- | :--- | :--- | :--- |
| Unit & E2E Tests | `go test ./...` | **PASS** (1,083 passed, 59 packages) | Run on Windows `amd64` (`go1.27.4`) |
| Static Analysis | `go vet ./...` | **PASS** (0 issues) | Clean |
| Race Detector (local) | `go test -race ./...` | **Blocked locally** (`CGO_ENABLED=1` requires `gcc` on Windows) | Enforced in CI on `ubuntu-latest` and `macos-latest` |
| Latest GitHub Release | `GET /repos/mohammedrefaat/go-anything/releases/latest` | `v1.1.3` | 17 assets (`Linux_x86_64`, `Linux_arm64`, `macOS_x86_64`, `macOS_arm64`, `Windows_x86_64`, `.sbom.json`, `.sigstore.json`, `checksums.txt`, `checksums.txt.sigstore.json`) |

---

## Audit Findings

### P0 — Release & Installation Reliability (Blockers)

| ID | Severity | Finding | Evidence | Recommended Fix |
| :--- | :---: | :--- | :--- | :--- |
| **AUD-01** | **P0** | **Linux/macOS install script in `docs/install.md` 404s on actual release assets.** | `docs/install.md:30-40` hardcodes `VERSION="1.1.0"`, lowercases OS (`linux`/`darwin`), and maps arch to `amd64`. Actual `v1.1.3` assets in `.goreleaser.yaml:40-47` use `Linux`/`macOS` and `x86_64`/`arm64` (e.g., `go-anything_1.1.3_Linux_x86_64.tar.gz`). | Dynamically resolve latest version from GitHub Releases API (with `VERSION` override), map OS to `Linux`/`macOS` and arch to `x86_64`/`arm64`, and provide tested `packaging/install.sh`. |
| **AUD-02** | **P0** | **Windows PowerShell install script in `docs/install.md` 404s and silently skips Cosign.** | `docs/install.md:77-94` hardcodes `$Version = "1.1.0"`, `$Artifact = "go-anything_${Version}_windows_amd64.zip"` (actual asset is `Windows_x86_64.zip`), and wraps `cosign verify-blob` in `if (Get-Command cosign ...)` without checking `$LASTEXITCODE` or failing closed. | Resolve latest version dynamically, use `Windows_x86_64.zip`, fail closed when `cosign` is missing or fails (with explicit `-SkipCosign` opt-out and security warning), and provide tested `packaging/install.ps1`. |
| **AUD-03** | **P0** | **npm installer (`packaging/npm/`) has hardcoded `1.1.0` and mishandles `win32/arm64` + binary shim.** | `packaging/npm/package.json:3` and `packaging/npm/scripts/install.js:7` hardcode `1.1.0`. `.goreleaser.yaml:25-27` ignores `windows/arm64`, so `install.js` attempts a 404 download on Windows ARM64. `install.js` also lacks automated platform-mapping tests. | Bump npm package to `1.1.4`, read version from `package.json`, reject `win32/arm64` cleanly with `go install` guidance, document SHA-256 + optional Cosign trust model, and add Node unit tests for all platforms. |
| **AUD-04** | **P0** | **No automated tests for installation scripts or end-to-end release artifact extraction.** | Neither `docs/install.md` snippets nor `packaging/npm/scripts/install.js` have CI tests validating OS/arch resolution, checksum verification, or `go-anything version` execution. | Add unit tests for `install.js`, `install.sh` (bash), and `install.ps1` (PowerShell) using mock archives/checksums, plus a manual/scheduled live-release smoke test. |

### P0 — Documentation Consistency

| ID | Severity | Finding | Evidence | Recommended Fix |
| :--- | :---: | :--- | :--- | :--- |
| **AUD-05** | **P0** | **`CHANGELOG.md` is missing `v1.1.1`, `v1.1.2`, `v1.1.3`, and `v1.1.4` and overclaims Homebrew/Scoop.** | `CHANGELOG.md:8` stops at `[1.1.0] - 2026-11-29`. Line 43 claims "GoReleaser Homebrew tap, Scoop bucket", which are not configured in `.goreleaser.yaml`. | Add accurate `[1.1.1]`, `[1.1.2]`, `[1.1.3]`, and `[1.1.4]` entries derived from git history; remove unconfigured Homebrew/Scoop claims. |
| **AUD-06** | **P0** | **`docs/packaging.md` contradicts actual SBOM generation.** | `docs/packaging.md:13` states "Automated SBOM generation is planned for `v1.3.0`", while `.goreleaser.yaml:62-63` and `v1.1.3` already publish `.sbom.json` for every archive. | Update `docs/packaging.md` to document actual `.sbom.json`, `.sigstore.json`, `checksums.txt`, and SLSA provenance attestations. |
| **AUD-07** | **P0** | **`docs/roadmap.md` and `docs/USER_GUIDE.md` reference `v1.1.0` as current instead of `v1.1.4`.** | `docs/roadmap.md:28` lists `v1.1.0 (Current)`; `docs/USER_GUIDE.md:137` shows `v1.1.0`; `action.yml:26` cites `v1.1.1`. | Align current release references to `v1.1.4` (while preserving `profile_version: "1.1.0"` per ADR-008/ADR-009). |
| **AUD-08** | **P1** | **Benchmark Go version note says `go1.26+` while `go.mod` requires `1.27.4`.** | `README.md:149` and `demo/real-world/*/RESULTS.md:7` list `go1.26+` (historical run) without clarifying `go.mod` requires `1.27.4+`. | Clarify `go1.26+` was the runtime at benchmark capture time and `go1.27.4+` is required to build `go-anything`. |

### P0 — First-Time User Experience

| ID | Severity | Finding | Evidence | Recommended Fix |
| :--- | :---: | :--- | :--- | :--- |
| **AUD-09** | **P0** | **Quickstart in `README.md` requires a user's own `/path/to/my-service` and `./legacy-service`.** | `README.md:87-104` uses placeholder paths (`/path/to/my-service`, `./legacy-service --health`), so a first-time user cannot copy-paste and run it immediately. | Create a self-contained `demo/quickstart/` Python HTTP service with health & business endpoints, validation, and deterministic responses; update Quickstart to run directly against it. |
| **AUD-10** | **P0** | **Manual vs. AI-assisted workflows are not explicitly contrasted in Quickstart.** | `README.md` shows CLI commands only; `docs/USER_GUIDE.md` covers MCP separately. | Document explicit **Manual** and **AI-Assisted (MCP)** paths with clear boundaries (what the agent sees/modifies, human-only `approve`/`promote`/`lift`). |
| **AUD-11** | **P0** | **No CI job validates the Quickstart end-to-end.** | `.github/workflows/ci.yml` tests `testdata/dogfood_service` but not the user-facing Quickstart. | Add a `quickstart` job in `.github/workflows/ci.yml` that runs the exact documented Quickstart commands against `demo/quickstart/`. |

### P1 — Community, CI & Adoption Infrastructure

| ID | Severity | Finding | Evidence | Recommended Fix |
| :--- | :---: | :--- | :--- | :--- |
| **AUD-12** | **P1** | **Missing GitHub issue templates and PR template.** | `.github/` contains only `workflows/` and `dependabot.yml` — no `ISSUE_TEMPLATE/` or `PULL_REQUEST_TEMPLATE.md`. | Add `bug_report.yml`, `feature_request.yml`, `source_adapter_request.yml`, `config.yml`, and `PULL_REQUEST_TEMPLATE.md`. |
| **AUD-13** | **P1** | **GitHub Discussions is disabled and no adoption playbook exists.** | `has_discussions: false` on GitHub repo; no `ADOPTION_PLAYBOOK.md`. | Create `ADOPTION_PLAYBOOK.md` with manual Discussions setup steps, onboarding flow, and privacy-first adoption metrics. |
| **AUD-14** | **P2** | **GitHub Pages landing page (`docs/index.html`) lacks Quickstart card and `v1.1.4` links.** | `docs/index.html` links `how-it-works.md`, `install.md`, etc., but has no dedicated Quickstart/Demo link. | Add Quickstart & Demo cards and clean navigation to `docs/index.html`. |

---

## Prioritized Implementation Plan (for v1.1.4)

1. **Phase B — Critical Fixes:**
   - Create `packaging/install.sh` and `packaging/install.ps1` with dynamic latest-release resolution, exact GoReleaser asset naming (`Linux`/`macOS`/`Windows`, `x86_64`/`arm64`), fail-closed SHA-256 + Cosign verification (with explicit opt-out flag + warning on Windows/CI), and automated tests.
   - Update `packaging/npm/package.json` (`1.1.4`) and `packaging/npm/scripts/install.js` + add `packaging/npm/test/install.test.js`.
   - Update `docs/install.md`, `docs/packaging.md`, `CHANGELOG.md`, `docs/roadmap.md`, `docs/USER_GUIDE.md`, and `action.yml`.
2. **Phase C — Adoption Experience:**
   - Create self-contained `demo/quickstart/` (Python HTTP service + Go port example + deterministic cases).
   - Rewrite `README.md` Quickstart and first-screen structure (preserving all `readme_links_test.go` anchors/links) with Manual vs. AI-assisted workflows.
   - Create `ADOPTION_PLAYBOOK.md` and update `docs/index.html`.
3. **Phase D — CI & Community:**
   - Add `.github/ISSUE_TEMPLATE/*` and `.github/PULL_REQUEST_TEMPLATE.md`.
   - Update `.github/workflows/ci.yml` to run install-script tests, npm install tests, and Quickstart E2E validation.
4. **Phase E — Final Verification:**
   - Run `gofmt -s -w .`, `go vet ./...`, `go test ./...`, `go run ./tools/genstatus --check`, npm/install script tests, and Quickstart validation against `demo/quickstart/`.
   - Produce final report (without creating tags, pushing, or publishing).
