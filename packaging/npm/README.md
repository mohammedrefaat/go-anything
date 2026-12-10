# `gograft` npm Package

Cross-platform npm wrapper for the [`gograft`](https://github.com/mohammedrefaat/gograft) incremental Go migration engine.

## Installation

```bash
# Global install
npm install -g gograft
gograft version && gograft doctor

# Or run directly without global install
npx gograft --help
```

## Local / Source Usage

```bash
cd packaging/npm
npm install
npx gograft --help
```

## Security & Limitations

1. **SHA-256 Verification Only:** The `postinstall` script downloads the matching prebuilt binary from GitHub Releases (`https://github.com/mohammedrefaat/gograft/releases`) and verifies its SHA-256 digest against `checksums.txt` (fail-closed on mismatch).
2. **No Automatic Cosign Verification:** Unlike `packaging/install.sh` and `packaging/install.ps1`, `postinstall` does **not** invoke `cosign verify-blob`. Verify `checksums.txt.sigstore.json` manually or use the official installer scripts when Cosign provenance verification is required.
3. **Unsupported Platforms:** `win32/arm64` has no prebuilt release archive; `postinstall` exits with guidance to build via `go install`.
4. **Local Execution:** The installed binary runs locally with zero telemetry and fail-closed secret redaction.
