# gograft — Launch Readiness Audit (v0.1.0 / v0.1.1)

**Audit Date:** 2026-12-07 (Updated 2026-12-10 for `v0.1.1`)  
**Repository:** `github.com/mohammedrefaat/gograft`  
**Current Release:** `v0.1.1` (initial launch: `v0.1.0`)  
**Go Toolchain:** `go1.27.5` (`go.mod`; initial `v0.1.0` audit ran on `go1.27.4`)

---

## Executive Summary

All **P0/P1 launch-readiness items** for `v0.1.0` and `v0.1.1` have been implemented and verified. Positioning across `README.md`, `README.ar.md`, and `docs/index.html` states clearly that `gograft` orchestrates migrations, captures behavior, verifies Go implementations via replay/differential testing, and enforces human-controlled cutovers. Version references are aligned across docs, `action.yml`, `ADOPTION_PLAYBOOK.md`, and `packaging/npm/` (`profile_version: "1.1.0"` preserved). Historical benchmark claims are transparently qualified with methodology, startup-overhead scope, and missing hardware/variance notes.

Status of the three post-`v0.1.0` operational follow-ups:
- **AUD-03 (npm Registry Publication) — Resolved (Published `0.1.1`):** `gograft@0.1.1` is published on npm with `--provenance` via the `publish-npm` job in `.github/workflows/release.yml`, and live `npm exec --package=gograft@0.1.1` execution is verified. Note: `packaging/npm` `postinstall` verifies SHA-256 only (not Cosign) by design; Cosign verification is enforced by `install.sh` / `install.ps1`.
- **AUD-04 (Cross-OS Live Release Verification) — Automated in CI (Pending Next CI/Tag Run for Cosign):** Added `verify-live-release` (`ubuntu-latest`, `macos-latest`, `windows-latest` with real `cosign` + `install.sh` / `install.ps1`) and `verify-live-npm` (`ubuntu-latest`, `windows-latest`) to `.github/workflows/release.yml` (supports tag pushes and `workflow_dispatch` with `verify_tag`). Locally on Windows, live `install.ps1 -Version 0.1.1 -SkipCosign` (SHA-256 verified) and `npm exec --package=gograft@0.1.1` passed; live `cosign` verification locally remains blocked by absence of `cosign` on the Windows host.
- **AUD-13 (GitHub Community Metadata) — Partially Resolved:** `has_discussions` (`true`), `has_pages` (`true`, live at `https://mohammedrefaat.github.io/gograft/`), `description`, `9 topics`, and **Repository Homepage URL** (`https://mohammedrefaat.github.io/gograft/`) are now configured on GitHub. Only creating the **Migration Experiences** Discussions category remains a manual GitHub Settings/UI action.

---

## Pre-v0.1.0 Verification

| Check | Command | Result | Notes |
| :--- | :--- | :--- | :--- |
| Go Formatting | `gofmt -s -w .` / `gofmt -l .` | **PASS** (clean) | Zero unformatted files |
| Static Analysis (`go vet`) | `rtk go vet ./...` | **PASS** (0 issues) | Clean |
| Static Analysis (`staticcheck`) | `staticcheck ./...` | **PASS** (0 issues) | Clean |
| Status & MCP Docs Drift | `rtk go run ./tools/genstatus --check` | **PASS** | `STATUS.md` and MCP tool docs up to date |
| Unit & E2E Tests | `rtk go test ./...` | **PASS** (1,110 passed, 59 packages) | Run on Windows `amd64` (`go1.27.4`) |
| Race Detector (local) | `go test -race ./...` | **Blocked locally** (`gcc` not on `PATH` on Windows) | Enforced in CI on `ubuntu-latest` and `macos-latest` |
| Windows Installer Tests | `powershell -NoProfile -ExecutionPolicy Bypass -File packaging/test_install.ps1` | **PASS** | Dry-run matrix, ARM64 rejection, missing Cosign, Cosign failure, checksum mismatch, verified E2E install (`gograft 0.1.0`) |
| npm Installer Tests | `node --test packaging/npm/test/install.test.js` | **PASS** (7/7 passed) | Platform mapping, `win32/arm64` rejection, PowerShell escaping, checksum mismatch, `bin/cli.js` shim |
| npm Package Dry-Run | `npm pack --dry-run` (in `packaging/npm/`) | **PASS** (5 files, 20.3 kB) | `LICENSE`, `README.md`, `bin/cli.js`, `package.json`, `scripts/install.js` |

---

## Finding Resolution Status

### P0 — Release & Installation Reliability

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-01** | **P0** | Linux/macOS install script (`packaging/install.sh`) asset resolution & verification. | **Resolved** | Resolves latest tag dynamically, maps `Linux`/`macOS` and `x86_64`/`arm64`, fails closed on missing/failing `cosign` and SHA-256 mismatch. Verified by `packaging/test_install.sh` in CI. |
| **AUD-02** | **P0** | Windows PowerShell install script (`packaging/install.ps1`) asset resolution & Cosign fail-closed behavior. | **Resolved** | Uses `Windows_x86_64.zip`, rejects ARM64 with `go install` guidance, fails closed on missing/failing `cosign` (unless `-SkipCosign`). Verified by `packaging/test_install.ps1`. |
| **AUD-03** | **P0** | npm installer (`packaging/npm/`) version, `win32/arm64`, binary shim, and registry status. | **Resolved** *(SHA-256 only)* | Published `gograft@0.1.1` on npm via `publish-npm` (`--provenance`) in `.github/workflows/release.yml`. 7/7 tests pass, `npm pack --dry-run` clean (`10.9 kB` tarball), and live `npm exec --package=gograft@0.1.1 -- gograft version` verified. Intentionally verifies SHA-256 only (documented in `docs/packaging.md` and `packaging/npm/README.md`). |
| **AUD-04** | **P0** | Automated installer tests & live-release smoke testing. | **Partially Resolved** | Added `verify-live-release` (real `cosign` + `install.sh`/`install.ps1` across `ubuntu-latest`, `macos-latest`, `windows-latest`) and `verify-live-npm` to `.github/workflows/release.yml` (with `workflow_dispatch` `verify_tag`). Locally on Windows: mocked `test_install.ps1` and live `install.ps1 -Version 0.1.1 -SkipCosign` passed; live Cosign verification awaits a CI/tag run (`cosign` not installed locally). |

### P0/P1 — Documentation, Positioning & Benchmark Transparency

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-05** | **P0** | `CHANGELOG.md` alignment and `[Unreleased]` cleanup. | **Resolved** | Consolidated into `## [0.1.0] - 2026-12-07`. |
| **AUD-06** | **P0** | `docs/packaging.md` accuracy for SBOMs, Cosign, SLSA, and npm status. | **Resolved** | Documents `.sbom.json`, `.sigstore.json`, `checksums.txt`, SLSA provenance, and unreleased/SHA-256-only status of `packaging/npm`. |
| **AUD-07** | **P0** | Align release references in `docs/roadmap.md`, `docs/USER_GUIDE.md`, `action.yml`, `ADOPTION_PLAYBOOK.md`, and `.github/ISSUE_TEMPLATE/bug_report.yml`. | **Resolved** | Aligned to `v0.1.0` while preserving `profile_version: "1.1.0"`. |
| **AUD-08** | **P1** | Benchmark transparency (`1.38x` Node.js, `5.69x` Python worker) and Go iteration count discrepancy. | **Resolved** | Qualified as historical local measurements, corrected Python Go-run count (`200`), noted process startup overhead and missing hardware/variance metadata, and added contributor benchmark procedure in `docs/real-world.md`. |
| **AUD-09** | **P0** | Clear product positioning across English, Arabic, and GitHub Pages site. | **Resolved** | Integrated unified positioning into `README.md`, `README.ar.md`, and `docs/index.html`. |

### P1/P2 — Community & GitHub Settings

| ID | Severity | Finding | Status | Evidence |
| :--- | :---: | :--- | :---: | :--- |
| **AUD-12** | **P1** | GitHub issue templates and PR template. | **Resolved** | `.github/ISSUE_TEMPLATE/` (`bug_report.yml` set to `0.1.0`, `feature_request.yml`, `source_adapter_request.yml`, `config.yml`) and `.github/PULL_REQUEST_TEMPLATE.md`. |
| **AUD-13** | **P1** | GitHub Discussions & repository metadata. | **Partially Resolved** | `has_discussions: true` (categories: `Announcements`, `General`, `Ideas`, `Polls`, `Q&A`, `Show and Tell`), `description`, 9 `topics`, and **Homepage URL** (`https://mohammedrefaat.github.io/gograft/`) are set. Remaining manual GitHub UI action: create the `Migration Experiences` Discussions category. |
| **AUD-14** | **P2** | GitHub Pages landing page (`docs/index.html`). | **Resolved** | `has_pages: true`, live HTTP 200 at `https://mohammedrefaat.github.io/gograft/`, all doc links verified, positioning and GitHub/Releases links added. |
