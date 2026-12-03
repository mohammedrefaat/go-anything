<#
.SYNOPSIS
    Install go-anything from verified GitHub Release artifacts on Windows.
.DESCRIPTION
    Downloads the official Windows_x86_64 archive, verifies its Sigstore Cosign
    signature (fail-closed by default) and SHA-256 checksum, extracts go-anything.exe,
    and installs it to a user or custom bin directory.
#>
[CmdletBinding()]
param(
    [string]$Version = "",
    [string]$InstallDir = "$HOME\bin",
    [switch]$SkipCosign,
    [switch]$DryRun,
    [string]$ApiUrl = "https://api.github.com/repos/mohammedrefaat/go-anything/releases/latest",
    [string]$BaseUrl = "https://github.com/mohammedrefaat/go-anything/releases/download",
    [string]$TestArch = ""
)

$ErrorActionPreference = "Stop"

function Resolve-WindowsArch {
    param([string]$ArchInput)
    if ([string]::IsNullOrWhiteSpace($ArchInput)) {
        $ArchInput = $env:PROCESSOR_ARCHITECTURE
    }
    switch ($ArchInput.ToUpperInvariant()) {
        "AMD64"  { return "x86_64" }
        "X86_64" { return "x86_64" }
        default {
            throw "Unsupported Windows architecture '$ArchInput'. Prebuilt Windows binaries are published for x86_64 (AMD64) only. Build from source with: go install github.com/mohammedrefaat/go-anything/cmd/go-anything@latest"
        }
    }
}

$archName = Resolve-WindowsArch -ArchInput $TestArch

if ([string]::IsNullOrWhiteSpace($Version)) {
    $release = Invoke-RestMethod -Uri $ApiUrl
    if (-not $release.tag_name) {
        throw "Failed to resolve latest release tag from $ApiUrl"
    }
    $Version = $release.tag_name
}
$Version = $Version.TrimStart("v")

$artifact = "go-anything_${Version}_Windows_${archName}.zip"
$releaseUrl = "$BaseUrl/v$Version"

if ($DryRun) {
    Write-Output "version=$Version"
    Write-Output "os=Windows"
    Write-Output "arch=$archName"
    Write-Output "artifact=$artifact"
    Write-Output "url=$releaseUrl/$artifact"
    return
}

if (-not $SkipCosign) {
    if (-not (Get-Command cosign -ErrorAction SilentlyContinue)) {
        throw "Cosign is required for cryptographic signature verification of checksums.txt. Install cosign (https://docs.sigstore.dev/cosign/system_config/installation/) and re-run, or pass -SkipCosign to fall back to SHA-256 verification only (NOT equivalent to signed verification)."
    }
}

function Get-ReleaseFile {
    param(
        [Parameter(Mandatory = $true)][string]$Uri,
        [Parameter(Mandatory = $true)][string]$OutFile
    )
    $parsed = [System.Uri]$Uri
    if ($parsed.Scheme -eq "file") {
        Copy-Item -LiteralPath $parsed.LocalPath -Destination $OutFile -Force
        return
    }
    Invoke-WebRequest -Uri $Uri -OutFile $OutFile
}

$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("go-anything-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmpDir | Out-Null

try {
    $archivePath = Join-Path $tmpDir $artifact
    $checksumsPath = Join-Path $tmpDir "checksums.txt"
    $bundlePath = Join-Path $tmpDir "checksums.txt.sigstore.json"

    Write-Host "Downloading go-anything v$Version (Windows/$archName)..."
    Get-ReleaseFile -Uri "$releaseUrl/$artifact" -OutFile $archivePath
    Get-ReleaseFile -Uri "$releaseUrl/checksums.txt" -OutFile $checksumsPath

    if (-not $SkipCosign) {
        Get-ReleaseFile -Uri "$releaseUrl/checksums.txt.sigstore.json" -OutFile $bundlePath
        Write-Host "Verifying Cosign signature bundle..."
        & cosign verify-blob `
            --bundle $bundlePath `
            --certificate-identity-regexp "^https://github\.com/mohammedrefaat/go-anything/\.github/workflows/release\.yml@refs/tags/v.*$" `
            --certificate-oidc-issuer "https://token.actions.githubusercontent.com" `
            $checksumsPath
        if ($LASTEXITCODE -ne 0) {
            throw "Security Check Failed: Cosign signature verification failed (exit code $LASTEXITCODE)."
        }
    } else {
        Write-Warning "SECURITY WARNING: -SkipCosign specified. Skipping Sigstore Cosign signature verification!"
    }

    Write-Host "Verifying SHA-256 checksum..."
    $expectedHash = $null
    foreach ($line in (Get-Content -Path $checksumsPath)) {
        if ($line -match '^\s*([a-fA-F0-9]{64})\s+(.+?)\s*$') {
            if ($Matches[2] -eq $artifact) {
                $expectedHash = $Matches[1].ToLowerInvariant()
                break
            }
        }
    }
    if (-not $expectedHash) {
        throw "Security Check Failed: SHA-256 checksum for $artifact not found in checksums.txt."
    }

    $actualHash = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToLowerInvariant()
    if ($expectedHash -ne $actualHash) {
        throw "Security Check Failed: SHA-256 checksum mismatch for $artifact! Expected: $expectedHash, Actual: $actualHash"
    }
    Write-Host "Checksum verified: $actualHash" -ForegroundColor Green

    $extractDir = Join-Path $tmpDir "extracted"
    Expand-Archive -Path $archivePath -DestinationPath $extractDir -Force

    if (-not (Test-Path $InstallDir)) {
        New-Item -ItemType Directory -Path $InstallDir | Out-Null
    }
    $destExe = Join-Path $InstallDir "go-anything.exe"
    Move-Item -Path (Join-Path $extractDir "go-anything.exe") -Destination $destExe -Force

    Write-Host "Installed go-anything v$Version to $destExe" -ForegroundColor Green
    if ($env:Path -notlike "*$InstallDir*") {
        Write-Host "Note: add $InstallDir to your PATH:"
        Write-Host "  `$env:Path += `";$InstallDir`""
    }

    & $destExe version
}
finally {
    if (Test-Path $tmpDir) {
        Remove-Item -Recurse -Force $tmpDir
    }
}
