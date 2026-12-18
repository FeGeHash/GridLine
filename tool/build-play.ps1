$ErrorActionPreference = 'Stop'
$folder = Join-Path $HOME '.gridline-signing'
if ($env:ORG_GRADLE_PROJECT_compactApk) { throw 'Clear compactApk before a Play build.' }
if ($env:GRIDLINE_UPLOAD_STORE -or $env:GRIDLINE_UPLOAD_PASSWORD) { throw 'Use a clean shell for the local signing profile.' }
Push-Location "$PSScriptRoot/.."
try {
    $env:GRIDLINE_UPLOAD_STORE = (Resolve-Path "$folder/upload.p12").Path
    $secure = Get-Content "$folder/upload.dpapi" | ConvertTo-SecureString
    $env:GRIDLINE_UPLOAD_PASSWORD = [System.Net.NetworkCredential]::new('', $secure).Password
    flutter build appbundle --release --no-pub --dart-define=GRIDLINE_PRIVATE_PRO=false
    if ($LASTEXITCODE -ne 0) { throw 'Play build failed' }
} finally {
    $env:GRIDLINE_UPLOAD_PASSWORD = $null
    $env:GRIDLINE_UPLOAD_STORE = $null
    Pop-Location
}
