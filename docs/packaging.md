# Packaging & Distribution

`go-anything` is distributed as signed, cross-platform standalone binaries with zero external runtime dependencies.

---

## Release Pipeline

Every official release of `go-anything` is built and published automatically via GitHub Actions (`.github/workflows/release.yml`) using **GoReleaser**:

- **Cross-compiled binaries** (`CGO_ENABLED=0`, `-trimpath`) for:
  - Linux (`x86_64`, `arm64`) — `.tar.gz`
  - macOS (`x86_64`, `arm64`) — `.tar.gz`
  - Windows (`x86_64`) — `.zip`
- **SHA-256 checksums:** `checksums.txt` covering all release archives.
- **Keyless Cosign signatures:** `.sigstore.json` bundles for `checksums.txt` and every archive, signed via GitHub Actions OIDC (`https://token.actions.githubusercontent.com`).
- **Software Bill of Materials (SBOM):** Syft-generated `.sbom.json` for every archive.
- **SLSA Build Provenance Attestation:** Generated via `actions/attest-build-provenance` for archives, SBOMs, and `checksums.txt`.

---

## Installation Channels

### 1. Prebuilt GitHub Release Binaries (Recommended)

Use [`packaging/install.sh`](../packaging/install.sh) (Linux/macOS) or [`packaging/install.ps1`](../packaging/install.ps1) (Windows), or verify manually:

```bash
# Verify signature with Cosign
cosign verify-blob \
  --bundle checksums.txt.sigstore.json \
  --certificate-identity-regexp "^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  checksums.txt

# Verify checksum
sha256sum --ignore-missing -c checksums.txt
```

See [docs/install.md](install.md) for full platform instructions and the release trust model.

### 2. Direct Go Install

```bash
go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest
```

*(Matches the `github.com/mohammedrefaat/go-anything` module path in `go.mod`; v2+ Go module installs require a `/v2` module path suffix.)*

### 3. npm Wrapper (`packaging/npm` — Unreleased / Source-Only)

The `packaging/npm` wrapper is maintained in-repo with SHA-256 verification during `postinstall` (and does **not** invoke Cosign automatically). It is **not yet published to the npm registry**, and Homebrew/Scoop packages are not currently published.

---

## Versioning Policy

- We strictly adhere to **Semantic Versioning 2.0.0**.
- Schemas in `schemas/v1/` are frozen and permanent.
- Extensions and command output contracts in `schemas/v2/` maintain backwards compatibility.
