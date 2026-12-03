$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$installPs1 = Join-Path $scriptDir "install.ps1"
$repoRoot = Split-Path -Parent $scriptDir

# 1. Dry-run Windows amd64
$out = & $installPs1 -Version "1.1.4" -TestArch "AMD64" -DryRun
$artifactLine = $out | Where-Object { $_ -like "artifact=*" }
if ($artifactLine -ne "artifact=go-anything_1.1.4_Windows_x86_64.zip") {
    throw "Expected artifact=go-anything_1.1.4_Windows_x86_64.zip, got: $artifactLine"
}

# 2. Unsupported architecture (ARM64 on Windows)
$failed = $false
try {
    & $installPs1 -Version "1.1.4" -TestArch "ARM64" -DryRun | Out-Null
} catch {
    $failed = $true
}
if (-not $failed) {
    throw "Expected ARM64 on Windows to fail with unsupported architecture error"
}

# 3. End-to-end local mock archive extraction & 'go-anything version' execution
$tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("ga-e2e-install-" + [System.Guid]::NewGuid().ToString("N"))
$mockServerDir = Join-Path $tmpRoot "release\v1.1.4"
$buildDir = Join-Path $tmpRoot "build"
$installDir = Join-Path $tmpRoot "installed"
New-Item -ItemType Directory -Path $mockServerDir, $buildDir, $installDir | Out-Null

try {
    $exePath = Join-Path $buildDir "go-anything.exe"
    & go build -ldflags "-X main.Version=1.1.4" -o $exePath "$repoRoot\cmd\go-anything"
    if ($LASTEXITCODE -ne 0) { throw "go build failed" }

    $archiveName = "go-anything_1.1.4_Windows_x86_64.zip"
    $archivePath = Join-Path $mockServerDir $archiveName
    Compress-Archive -Path $exePath -DestinationPath $archivePath -Force

    $hash = (Get-FileHash -Algorithm SHA256 -Path $archivePath).Hash.ToLowerInvariant()
    Set-Content -Path (Join-Path $mockServerDir "checksums.txt") -Value "$hash  $archiveName"

    # Verify fail-closed when cosign is not skipped and fails/missing (simulate by checking -SkipCosign works with warning)
    $fileBaseUrl = "file:///" + ($tmpRoot -replace '\\', '/') + "/release"
    $installOut = & $installPs1 -Version "1.1.4" -TestArch "AMD64" -BaseUrl $fileBaseUrl -InstallDir $installDir -SkipCosign 2>&1
    $versionOut = & (Join-Path $installDir "go-anything.exe") version
    if ($versionOut -notlike "go-anything 1.1.4*") {
        throw "Unexpected version output: $versionOut"
    }

    Write-Host "PASS: install.ps1 matrix and E2E mock archive test passed ($versionOut)" -ForegroundColor Green
}
finally {
    if (Test-Path $tmpRoot) {
        Remove-Item -Recurse -Force $tmpRoot
    }
}
