# `go-anything` npm Package

Cross-platform npm wrapper for the `go-anything` application migration engine.

> [!NOTE]
> **Distribution Status:** This package is currently maintained in-repo (`packaging/npm/`) and is **not yet published to the npm registry**.
> Use the verified release installers (`packaging/install.sh` / `packaging/install.ps1`) or `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest` for supported installation.

## Local / Source Usage

```bash
cd packaging/npm
npm install
npx go-anything --help
```

## Security & Limitations

1. **SHA-256 Verification Only:** The `postinstall` script downloads the matching prebuilt binary from GitHub Releases (`https://github.com/mohammedrefaat/go-anything/releases`) and verifies its SHA-256 digest against `checksums.txt` (fail-closed on mismatch).
2. **No Automatic Cosign Verification:** Unlike `packaging/install.sh` and `packaging/install.ps1`, `postinstall` does **not** invoke `cosign verify-blob`. Verify `checksums.txt.sigstore.json` manually or use the official installer scripts when Cosign provenance verification is required.
3. **Unsupported Platforms:** `win32/arm64` has no prebuilt release archive; `postinstall` exits with guidance to build via `go install`.
4. **Local Execution:** The installed binary runs locally with zero telemetry and fail-closed secret redaction.
