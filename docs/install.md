# Installing and Verifying go-anything

This guide describes how to download, cryptographically verify, and install prebuilt `go-anything` release binaries or compile from source.

---

## Supported Platforms

Official prebuilt binaries are published for every tagged release on [GitHub Releases](https://github.com/mohammedrefaat/go-anything/releases):

| Operating System | Architecture | Artifact Name | Format |
| :--- | :--- | :--- | :--- |
| **Linux** | `amd64` (`x86_64`) | `go-anything_<version>_Linux_x86_64.tar.gz` | Tarball (`tar.gz`) |
| **Linux** | `arm64` (`aarch64`) | `go-anything_<version>_Linux_arm64.tar.gz` | Tarball (`tar.gz`) |
| **macOS** | `arm64` (Apple Silicon) | `go-anything_<version>_macOS_arm64.tar.gz` | Tarball (`tar.gz`) |
| **macOS** | `amd64` (`x86_64`, Intel) | `go-anything_<version>_macOS_x86_64.tar.gz` | Tarball (`tar.gz`) |
| **Windows** | `amd64` (`x86_64`) | `go-anything_<version>_Windows_x86_64.zip` | Zip Archive (`.zip`) |

> [!NOTE]
> Windows `arm64` prebuilt archives are not currently published. On Windows ARM64, install from source using `go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest`.

All release artifacts are built using pure Go (`CGO_ENABLED=0`) with `-trimpath` flags, include SPDX/Syft SBOMs (`.sbom.json`), and are cryptographically signed using keyless [Sigstore Cosign](https://github.com/sigstore/cosign) (`.sigstore.json`).

---

## Release Trust Model

`go-anything` release verification uses a two-layer **fail-closed** model:

1. **Sigstore Cosign Signature (Identity + Provenance):**
   - Verifies `checksums.txt` against `checksums.txt.sigstore.json` using GitHub Actions OIDC (`https://token.actions.githubusercontent.com`) and certificate identity regex `^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$`.
   - Arbitrary signatures from other repositories, workflows, or forks are rejected.
2. **SHA-256 Digest (`checksums.txt`):**
   - Verifies the downloaded archive matches the signed `checksums.txt` entry before extraction.
3. **Explicit Opt-Out Warning:**
   - The official installer scripts (`packaging/install.sh` and `packaging/install.ps1`) **require `cosign` by default** and abort if `cosign` is missing or verification fails.
   - Passing `--skip-cosign` (Linux/macOS) or `-SkipCosign` (Windows) downgrades verification to **SHA-256 transport integrity only** and is **not** equivalent to Cosign-verified installation.
4. **Installer Scripts Are Not Signed:**
   - The installer scripts are convenience helpers fetched from the repository, not signed release artifacts. Only the release archive and `checksums.txt` are covered by the Cosign signature. Prefer the manual verified steps below, or review a pinned copy of the installer before running it.

---

## 1. Install from Prebuilt Binaries

The manual steps below are the **recommended** installation path: every command is gated on the previous verification step, so a failed Cosign signature check or a failed SHA-256 check stops the flow before extraction and installation.

### Linux & macOS (Bash / Zsh)

```bash
set -euo pipefail

# 1. Resolve the latest release version and target platform
VERSION="$(curl -fsSL https://api.github.com/repos/mohammedrefaat/go-anything/releases/latest | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v\?\([^"]*\)".*/\1/p' | head -n 1)"
[ -n "$VERSION" ] || { echo "error: failed to resolve latest release version" >&2; exit 1; }

case "$(uname -s)" in
  Linux)  OS="Linux" ;;
  Darwin) OS="macOS" ;;
  *) echo "Unsupported OS: $(uname -s)"; exit 1 ;;
esac

case "$(uname -m)" in
  x86_64|amd64)  ARCH="x86_64" ;;
  arm64|aarch64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

RELEASE_URL="https://github.com/mohammedrefaat/go-anything/releases/download/v${VERSION}"
ARTIFACT="go-anything_${VERSION}_${OS}_${ARCH}.tar.gz"

# 2. Download binary archive, checksums, and signature bundle
curl -fsSL -O "${RELEASE_URL}/${ARTIFACT}"
curl -fsSL -O "${RELEASE_URL}/checksums.txt"
curl -fsSL -O "${RELEASE_URL}/checksums.txt.sigstore.json"

# 3. Require Cosign and verify the signature (set -e aborts here on failure)
if ! command -v cosign >/dev/null 2>&1; then
  echo "error: cosign is required for signature verification. Install cosign and re-run." >&2
  exit 1
fi
cosign verify-blob \
  --bundle checksums.txt.sigstore.json \
  --certificate-identity-regexp "^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  checksums.txt

# 4. Verify SHA-256 checksum (set -e aborts here on mismatch)
if command -v sha256sum >/dev/null 2>&1; then
  awk -v artifact="${ARTIFACT}" '$2 == artifact' checksums.txt | sha256sum -c -
elif command -v shasum >/dev/null 2>&1; then
  awk -v artifact="${ARTIFACT}" '$2 == artifact' checksums.txt | shasum -a 256 -c -
else
  echo "error: neither sha256sum nor shasum is installed" >&2
  exit 1
fi

# 5. Extract and install — reached only after both checks pass
tar -xzf "${ARTIFACT}" go-anything
sudo install -m 0755 go-anything /usr/local/bin/go-anything
rm -f go-anything "${ARTIFACT}" checksums.txt checksums.txt.sigstore.json

# 6. Verify installation
go-anything version
```

### Windows (PowerShell)

```powershell
$ErrorActionPreference = "Stop"

# 1. Resolve the latest release version
$Version = (Invoke-RestMethod -Uri "https://api.github.com/repos/mohammedrefaat/go-anything/releases/latest").tag_name.TrimStart("v")
$Artifact = "go-anything_${Version}_Windows_x86_64.zip"
$ReleaseUrl = "https://github.com/mohammedrefaat/go-anything/releases/download/v$Version"

# 2. Download release archive, checksums, and signature bundle
Invoke-WebRequest -Uri "$ReleaseUrl/$Artifact" -OutFile $Artifact
Invoke-WebRequest -Uri "$ReleaseUrl/checksums.txt" -OutFile "checksums.txt"
Invoke-WebRequest -Uri "$ReleaseUrl/checksums.txt.sigstore.json" -OutFile "checksums.txt.sigstore.json"

# 3. Cryptographically verify signature with Cosign (fail-closed)
if (-not (Get-Command cosign -ErrorAction SilentlyContinue)) {
    throw "cosign is required for signature verification. Install cosign or run packaging/install.ps1 -SkipCosign (reduces trust to SHA-256 only)."
}
cosign verify-blob `
  --bundle checksums.txt.sigstore.json `
  --certificate-identity-regexp "^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$" `
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" `
  checksums.txt
if ($LASTEXITCODE -ne 0) { throw "Cosign verification failed!" }

# 4. Verify SHA-256 Checksum
$expectedHash = (Get-Content checksums.txt | Select-String -SimpleMatch "  $Artifact").Line.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries)[0].ToLower()
$actualHash = (Get-FileHash -Algorithm SHA256 $Artifact).Hash.ToLower()
if (-not $expectedHash -or $expectedHash -ne $actualHash) {
    throw "Security Check Failed: SHA-256 checksum mismatch for $Artifact!"
}
Write-Host "Checksum verified: $actualHash" -ForegroundColor Green

# 5. Extract and install — reached only after both checks pass
Expand-Archive -Path $Artifact -DestinationPath .\go-anything-bin -Force
$targetDir = "$HOME\bin"
if (!(Test-Path $targetDir)) { New-Item -ItemType Directory -Path $targetDir | Out-Null }
Move-Item .\go-anything-bin\go-anything.exe "$targetDir\go-anything.exe" -Force
Remove-Item -Recurse -Force .\go-anything-bin, $Artifact, checksums.txt, checksums.txt.sigstore.json

# 6. Verify installation
& "$targetDir\go-anything.exe" version
```

### Convenience Installers (Not Integrity-Checked)

> [!WARNING]
> The one-liners below download the installer script from the `main` branch and execute it immediately. The installer script itself is **not** signed or checksum-verified before execution — only the release archive it downloads is verified. If you need the installer code to be verified too, use the manual steps above, or download the script, review it, and pin it to a tag as shown.

**Linux & macOS:**

```bash
curl -fsSL https://raw.githubusercontent.com/mohammedrefaat/go-anything/main/packaging/install.sh | bash
```

To review the installer before running it (pinned to a tag):

```bash
curl -fsSL -o install.sh https://raw.githubusercontent.com/mohammedrefaat/go-anything/vX.Y.Z/packaging/install.sh
less install.sh
bash install.sh --version X.Y.Z
```

**Windows:**

```powershell
irm https://raw.githubusercontent.com/mohammedrefaat/go-anything/main/packaging/install.ps1 | iex
```

To review the installer before running it (pinned to a tag):

```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/mohammedrefaat/go-anything/vX.Y.Z/packaging/install.ps1" -OutFile install.ps1
Get-Content install.ps1
.\install.ps1 -Version X.Y.Z
```

Replace `vX.Y.Z` with the release tag you intend to install. `raw.githubusercontent.com` content is not covered by the release `checksums.txt`, so review is the only integrity control for the script itself.

---

## 2. Install via Go Toolchain (`go install`)

If you have Go 1.27.4+ installed:

```bash
go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest
go-anything version
```

Ensure `$(go env GOPATH)/bin` (typically `~/go/bin`) is included in your system `PATH`.

---

## 3. Install via npm (Experimental Wrapper)

An npm wrapper package is maintained in [`packaging/npm/`](../packaging/npm/README.md). Its `postinstall` script downloads the GitHub Release archive and verifies **SHA-256** against `checksums.txt` (it does **not** invoke Cosign automatically).

---

## 4. Build from Source

```bash
git clone https://github.com/mohammedrefaat/go-anything.git
cd go-anything

CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o ./bin/go-anything ./cmd/go-anything
./bin/go-anything version
```

---

## 5. Post-Installation Verification

```bash
go-anything version
go-anything doctor
```
