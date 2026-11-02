[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $repoRoot 'config/env/dev.json'
$googleServicesPath = Join-Path $repoRoot 'android/app/src/dev/google-services.json'
$apkPath = Join-Path $repoRoot 'build/app/outputs/flutter-apk/app-dev-release.apk'
$destination = Join-Path $repoRoot 'dist/apk/GreenPlan-Dev.apk'

if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Missing $configPath. Copy config/env/dev.json.example and use approved Development Firebase values."
}
if (-not (Test-Path -LiteralPath $googleServicesPath)) {
    throw "Missing $googleServicesPath. Export it from the approved Development Firebase Android app."
}

Push-Location $repoRoot
try {
    flutter build apk --release --flavor dev -t lib/main_dev.dart "--dart-define-from-file=$configPath"
    if ($LASTEXITCODE -ne 0) { throw "Flutter build failed with exit code $LASTEXITCODE." }
    if (-not (Test-Path -LiteralPath $apkPath)) { throw "Expected APK was not generated: $apkPath" }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
    Copy-Item -LiteralPath $apkPath -Destination $destination -Force
    $item = Get-Item -LiteralPath $destination
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $destination).Hash
    Write-Output "APK: $($item.FullName)"
    Write-Output "Bytes: $($item.Length)"
    Write-Output "SHA256: $hash"
} finally { Pop-Location }
