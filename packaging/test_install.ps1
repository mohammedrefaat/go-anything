$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$installPs1 = Join-Path $scriptDir "install.ps1"
$repoRoot = Split-Path -Parent $scriptDir

# 1. Dry-run Windows amd64
$out = & $installPs1 -Version "1.1.6" -TestArch "AMD64" -DryRun
$artifactLine = $out | Where-Object { $_ -like "artifact=*" }
if ($artifactLine -ne "artifact=go-anything_1.1.6_Windows_x86_64.zip") {
    throw "Expected artifact=go-anything_1.1.6_Windows_x86_64.zip, got: $artifactLine"
}

# 2. Unsupported architecture (ARM64 on Windows)
$failed = $false
try {
    & $installPs1 -Version "1.1.6" -TestArch "ARM64" -DryRun | Out-Null
} catch {
    $failed = $true
}
if (-not $failed) {
    throw "Expected ARM64 on Windows to fail with unsupported architecture error"
}

# 3. End-to-end local mock archive tests (Cosign failure, checksum mismatch, verified install)
$tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ga-e2e-install-" + [System.Guid]::NewGuid().ToString("N"))
$mockServerDir = Join-Path $tmpRoot "release\v1.1.6"
$buildDir = Join-Path $tmpRoot "build"
$installDir = Join-Path $tmpRoot "installed"
$mockBinPass = Join-Path $tmpRoot "bin-pass"
$mockBinFail = Join-Path $tmpRoot "bin-fail"
New-Item -ItemType Directory -Path $mockServerDir, $buildDir, $installDir, $mockBinPass, $mockBinFail | Out-Null

$origPath = $env:Path

try {
    $exePath = Join-Path $buildDir "go-anything.exe"
    & go build -ldflags "-X main.Version=1.1.6" -o $exePath "$repoRoot\cmd\go-anything"
    if ($LASTEXITCODE -ne 0) { throw "go build failed" }

    $archiveName = "go-anything_1.1.6_Windows_x86_64.zip"
    $archivePath = Join-Path $mockServerDir $archiveName
    Compress-Archive -Path $exePath -DestinationPath $archivePath -Force

    $realHash = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToLowerInvariant()
    $badHash = "0" * 64
    Set-Content -Path (Join-Path $mockServerDir "checksums.txt.sigstore.json") -Value '{"mock":"bundle"}'

    # Mock cosign binaries
    Set-Content -Path (Join-Path $mockBinPass "cosign.cmd") -Value "@echo off`r`nexit /b 0" -Encoding Ascii
    Set-Content -Path (Join-Path $mockBinFail "cosign.cmd") -Value "@echo off`r`nexit /b 1" -Encoding Ascii

    $fileBaseUrl = "file:///" + ($tmpRoot -replace '\\', '/') + "/release"

    # 3a. Missing cosign must abort fail-closed when -SkipCosign is not specified
    if (-not (Get-Command cosign -ErrorAction SilentlyContinue)) {
        $missingCosignFailed = $false
        try {
            & $installPs1 -Version "1.1.6" -TestArch "AMD64" -BaseUrl $fileBaseUrl -InstallDir $installDir | Out-Null
        } catch {
            if ($_.Exception.Message -like "*Cosign is required*") {
                $missingCosignFailed = $true
            } else {
                throw "Unexpected error on missing Cosign: $($_.Exception.Message)"
            }
        }
        if (-not $missingCosignFailed) {
            throw "Expected missing Cosign to abort installation"
        }
    }

    # 3b. Cosign verification failure must abort fail-closed before installing
    Set-Content -Path (Join-Path $mockServerDir "checksums.txt") -Value "$realHash  $archiveName"
    $env:Path = "$mockBinFail;$origPath"
    $cosignFailed = $false
    try {
        & $installPs1 -Version "1.1.6" -TestArch "AMD64" -BaseUrl $fileBaseUrl -InstallDir $installDir | Out-Null
    } catch {
        if ($_.Exception.Message -like "*Cosign signature verification failed*") {
            $cosignFailed = $true
        } else {
            throw "Unexpected error on Cosign failure: $($_.Exception.Message)"
        }
    }
    if (-not $cosignFailed) {
        throw "Expected Cosign verification failure to abort installation"
    }
    if (Test-Path (Join-Path $installDir "go-anything.exe")) {
        throw "Binary must not be installed when Cosign verification fails"
    }

    # 3c. Checksum mismatch must abort fail-closed before installing
    Set-Content -Path (Join-Path $mockServerDir "checksums.txt") -Value "$badHash  $archiveName"
    $env:Path = "$mockBinPass;$origPath"
    $checksumFailed = $false
    try {
        & $installPs1 -Version "1.1.6" -TestArch "AMD64" -BaseUrl $fileBaseUrl -InstallDir $installDir | Out-Null
    } catch {
        if ($_.Exception.Message -like "*SHA-256 checksum mismatch*") {
            $checksumFailed = $true
        } else {
            throw "Unexpected error on checksum mismatch: $($_.Exception.Message)"
        }
    }
    if (-not $checksumFailed) {
        throw "Expected SHA-256 checksum mismatch to abort installation"
    }
    if (Test-Path (Join-Path $installDir "go-anything.exe")) {
        throw "Binary must not be installed when checksum verification fails"
    }

    # 3c. Successful verified installation (Cosign + SHA-256)
    Set-Content -Path (Join-Path $mockServerDir "checksums.txt") -Value "$realHash  $archiveName"
    $env:Path = "$mockBinPass;$origPath"
    & $installPs1 -Version "1.1.6" -TestArch "AMD64" -BaseUrl $fileBaseUrl -InstallDir $installDir | Out-Null
    $installedExe = Join-Path $installDir "go-anything.exe"
    if (-not (Test-Path $installedExe)) {
        throw "Expected installed binary at $installedExe"
    }
    $versionOut = & $installedExe version
    if ($versionOut -notlike "go-anything 1.1.6*") {
        throw "Unexpected version output: $versionOut"
    }

    Write-Host "PASS: install.ps1 matrix, Cosign failure, checksum mismatch, and verified install tests passed ($versionOut)" -ForegroundColor Green
}
finally {
    $env:Path = $origPath
    if (Test-Path $tmpRoot) {
        Remove-Item -Recurse -Force $tmpRoot
    }
}
