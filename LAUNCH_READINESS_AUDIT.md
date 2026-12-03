# Go Anything — Launch Readiness Audit (Final Post-v1.1.4)

**Audit Date:** 2026-12-03  
**Repository:** `github.com/mohammedrefaat/go-anything`  
**Baseline Release:** `v1.1.3` (2026-12-02)  
**Target / Current Release:** `v1.1.4`  
**Go Toolchain:** `go1.27.4` (`go.mod`)

---

## Executive Summary

All **P0 blockers** identified in the pre-`v1.1.4` audit have been resolved or mitigated with automated verification. Cross-platform installers (`packaging/install.sh`, `packaging/install.ps1`, `packaging/npm/`), documentation consistency (`CHANGELOG.md`, `docs/packaging.md`, `docs/roadmap.md`, `docs/USER_GUIDE.md`, `README.md`, `README.ar.md`), the self-contained Python-to-Go Quickstart (`demo/quickstart/`), community templates, and CI checks (including Windows installer verification) are in place.

Two items remain **Partially Resolved** by design or external dependency:
- **AUD-04:** Mocked E2E installer tests (platform matrix, Cosign failure, checksum mismatch, and verified installation) run in CI on Linux and Windows, while a live-release smoke test against published GitHub Release assets remains a manual post-tag check.
- **AUD-13:** `ADOPTION_PLAYBOOK.md` is complete in-repo, while enabling GitHub Discussions (`has_discussions`) requires a manual repository settings toggle in the GitHub UI.

---

## Post-v1.1.4 Verification

| Check | Command | Result | Notes |
| :--- | :--- | :--- | :--- |
| Go Formatting | `gofmt -s -w .` | **PASS** (clean) | No formatting diffs |
| Static Analysis | `go vet ./...` | **PASS** (0 issues) | Clean |
| Status & MCP Docs Drift | `go run ./tools/genstatus --check` | **PASS** | `STATUS.md` and MCP tool docs up to date |
| Unit & E2E Tests | `rtk go test ./...` | **PASS** (1,085 passed, 59 packages) | Run on Windows `amd64` (`go1.27.4`) |
| Race Detector (local) | `go test -race ./...` | **Blocked locally** (`CGO_ENABLED=1` requires `gcc` on Windows) | Enforced in CI on `ubuntu-latest` and `macos-latest` |
| Windows Installer Tests | `powershell -NoProfile -ExecutionPolicy Bypass -File packaging/test_install.ps1` | **PASS** | Dry-run matrix, ARM64 rejection, Cosign failure, checksum mismatch, verified E2E install (`go-anything 1.1.4`) |
| npm Installer Tests | `node --test packaging/npm/test/install.test.js` | **PASS** (6/6 passed) | Platform mapping, `win32/arm64` rejection, PowerShell escaping, checksum mismatch |
| Repo Hygiene | `git ls-files "*__pycache__*" "*.pyc"` | **PASS** (0 tracked) | Removed 10 tracked `.pyc` files; added `__pycache__/`, `*.py[cod]`, `*$py.class` to `.gitignore` |

---

## Finding Resolution Status

### P0 — Release & Installation Reliability

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-01** | **P0** | Linux/macOS install script in `docs/install.md` 404s on actual release assets. | **Resolved** | `packaging/install.sh` resolves latest tag dynamically from GitHub Releases API (with `--version` override), maps `Linux`/`macOS` and `x86_64`/`arm64`, and `docs/install.md` delegates to it. Verified by `packaging/test_install.sh`. |
| **AUD-02** | **P0** | Windows PowerShell install script in `docs/install.md` 404s and silently skips Cosign. | **Resolved** | `packaging/install.ps1` resolves latest tag dynamically, uses `Windows_x86_64.zip`, fails closed when `cosign` is missing or returns non-zero (with explicit `-SkipCosign` opt-out and security warning), and `docs/install.md` delegates to it. Verified by `packaging/test_install.ps1`. |
| **AUD-03** | **P0** | npm installer (`packaging/npm/`) has hardcoded `1.1.0` and mishandles `win32/arm64` + binary shim. | **Resolved** | `packaging/npm/package.json` is bumped to `1.1.4`; `packaging/npm/scripts/install.js` reads version from `package.json`, rejects `win32/arm64` with `go install` guidance, and passes all 6 unit tests in `packaging/npm/test/install.test.js`. |
| **AUD-04** | **P0** | No automated tests for installation scripts or end-to-end release artifact extraction. | **Partially Resolved** | `packaging/test_install.sh`, `packaging/test_install.ps1`, and `packaging/npm/test/install.test.js` cover platform/arch resolution, Cosign verification failure, SHA-256 checksum mismatch, and E2E mock archive extraction + `go-anything version` execution in `.github/workflows/ci.yml` (`quickstart-and-install` on Linux and `install-windows` on Windows). A live-release smoke test against published GitHub Release assets remains a manual post-release step. |

### P0/P1 — Documentation Consistency

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-05** | **P0** | `CHANGELOG.md` is missing `v1.1.1`, `v1.1.2`, `v1.1.3`, and `v1.1.4` and overclaims Homebrew/Scoop. | **Resolved** | `CHANGELOG.md` includes `[1.1.1]`, `[1.1.2]`, `[1.1.3]`, and `[1.1.4]` entries and removes unconfigured Homebrew/Scoop claims. |
| **AUD-06** | **P0** | `docs/packaging.md` contradicts actual SBOM generation. | **Resolved** | `docs/packaging.md` documents `.sbom.json`, `.sigstore.json`, `checksums.txt`, and SLSA build provenance attestations matching `.goreleaser.yaml`. |
| **AUD-07** | **P0** | `docs/roadmap.md` and `docs/USER_GUIDE.md` reference `v1.1.0` as current instead of `v1.1.4`. | **Resolved** | `docs/roadmap.md` lists `v1.1.4 (Current ...)` and `action.yml` cites `v1.1.4` (while preserving `profile_version: "1.1.0"` per ADR-008/ADR-009). |
| **AUD-08** | **P1** | Benchmark Go version note says `go1.26+` while `go.mod` requires `1.27.4`. | **Resolved** | `README.md` clarifies `go1.26+` was used at benchmark capture time and `go1.27.4+` is required by `go.mod` to build `go-anything`. |

### P0 — First-Time User Experience

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-09** | **P0** | Quickstart in `README.md` requires a user's own `/path/to/my-service` and `./legacy-service`. | **Resolved** | Self-contained `demo/quickstart/` Python pricing service (`python/app.py`), Go port (`go/main.go`), and `run_quickstart.sh` are documented in `README.md`, `README.ar.md`, and `docs/quickstart.md`. |
| **AUD-10** | **P0** | Manual vs. AI-assisted workflows are not explicitly contrasted in Quickstart. | **Resolved** | `README.md`, `README.ar.md`, and `docs/quickstart.md` contrast Manual vs. AI-Assisted (MCP) workflows and reiterate human-only CLI controls (`approve`, `promote`, `lift`). |
| **AUD-11** | **P0** | No CI job validates the Quickstart end-to-end. | **Resolved** | `.github/workflows/ci.yml` (`quickstart-and-install` job) runs `bash demo/quickstart/run_quickstart.sh` on every push/PR to `main`. |

### P1/P2 — Community, CI & Adoption Infrastructure

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-12** | **P1** | Missing GitHub issue templates and PR template. | **Resolved** | Added `.github/ISSUE_TEMPLATE/` (`bug_report.yml`, `feature_request.yml`, `source_adapter_request.yml`, `config.yml`) and `.github/PULL_REQUEST_TEMPLATE.md`. |
| **AUD-13** | **P1** | GitHub Discussions is disabled and no adoption playbook exists. | **Partially Resolved** | `ADOPTION_PLAYBOOK.md` provides onboarding flow, privacy-first metrics, and 5 Discussions categories with formats (`Announcements`, `Q&A`, `Ideas`, `Show and Tell`, `Migration Experiences`); `has_discussions` on GitHub remains `false` (manual Settings toggle). |
| **AUD-14** | **P2** | GitHub Pages landing page (`docs/index.html`) lacks Quickstart card and `v1.1.4` links. | **Partially Resolved** | `docs/index.html` now includes Quickstart, User Guide, Features, Architecture, Roadmap, and a corrected GitHub `STATUS.md` link (fixing the broken `../STATUS.md` relative path under `/docs` Pages root); `has_pages` on GitHub remains `false` (manual Settings → Pages toggle). |

---

## Post-v1.1.4 Priority 2 Review

| Item | Finding | Status | Action / Recommendation |
| :--- | :--- | :---: | :--- |
| **Changelog Date** | `CHANGELOG.md` listed `v1.1.4` as `2026-12-02`, whereas GitHub Release `v1.1.4` was published at `2026-12-03T10:24:34Z`. | **Resolved** | Updated `## [1.1.4] - 2026-12-03` and added `## [Unreleased]` in `CHANGELOG.md`. |
| **GitHub Pages Readiness** | `docs/index.html` linked `../STATUS.md` (which 404s when `/docs` is served as Pages root) and omitted `USER_GUIDE.md`, `features.md`, `architecture.md`, and `roadmap.md`; `has_pages` is `false`. | **Partially Resolved** | Fixed `STATUS.md` link to GitHub blob URL and added missing doc cards in `docs/index.html`; maintainer must enable **Settings → Pages → `main` (`/docs`)**. |
| **GitHub Discussions** | `has_discussions` is `false` on GitHub. | **Manual Action** | Category formats and activation steps are ready in `ADOPTION_PLAYBOOK.md`; maintainer must enable **Settings → General → Features → Discussions**. |
| **Post-v1.1.4 `record` Fix (`3844b0e`)** | `3844b0e` (`fix(record): marshal structured JSON bodies when recording curl requests`) landed on `main` 26 minutes after `v1.1.4` was published. Without it, `record --curl` with JSON bodies (used in the Quickstart) fails to marshal structured JSON bodies. | **Patch Recommended (`v1.1.5`)** | **Recommend cutting a `v1.1.5` patch release** from `main` so first-time users installing the latest release binary get the `record --curl` fix along with the updated `README.ar.md`, installer tests, and `.gitignore` hygiene. |
