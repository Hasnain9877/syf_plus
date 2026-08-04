#!/usr/bin/env bash
set -euo pipefail
flutter --version
flutter doctor
flutter config --no-analytics
flutter clean
flutter pub get
echo "Bootstrap complete. Run: ./tool/run_fast.sh"
