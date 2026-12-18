$ErrorActionPreference = 'Stop'
if ($env:GRIDLINE_UPLOAD_STORE) { throw 'Use a shell without upload credentials.' }
$define = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('GRIDLINE_PRIVATE_PRO=true'))
Push-Location "$PSScriptRoot/../android"
try {
    # Use Android Studio JBR 25 via JAVA_HOME. Run flutter pub get first.
    ./gradlew.bat '-PcompactApk=true' '-Ptarget-platform=android-arm64' '-Psplit-per-abi=true' '-Ptree-shake-icons=true' "-Pdart-defines=$define" '-Ptarget=lib/main.dart' :app:assembleRelease
    if ($LASTEXITCODE -ne 0) { throw 'Private build failed' }
    Get-Item ../build/app/outputs/apk/release/app-arm64-v8a-release.apk
} finally {
    Pop-Location
}
