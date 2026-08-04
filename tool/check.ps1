$ErrorActionPreference = "Stop"
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
