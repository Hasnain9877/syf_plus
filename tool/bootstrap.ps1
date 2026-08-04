$ErrorActionPreference = "Stop"
Write-Host "== SYF Plus bootstrap ==" -ForegroundColor Cyan
flutter --version
flutter doctor
flutter config --no-analytics
flutter clean
flutter pub get
Write-Host "Bootstrap complete. Run: .\\tool\\run_fast.ps1" -ForegroundColor Green
