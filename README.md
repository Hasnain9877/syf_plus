# SYF Plus

SYF Plus is a Flutter social, creator, video, reels, events, remittance, and music application.

## Supported toolchain

- Flutter **3.44.6 stable**
- Dart **3.12.2**
- Java **17**
- Android SDK **36**
- Android Gradle Plugin **8.11.1**
- Gradle **8.13**

The project includes `.fvmrc`, so FVM users can run `fvm install` and `fvm flutter pub get`.

## First setup on Windows

1. Install Flutter 3.44.6 and Android Studio.
2. Select JDK 17 in Android Studio: Settings → Build Tools → Gradle.
3. Run:

```powershell
flutter doctor
.\tool\bootstrap.ps1
.\tool\run_fast.ps1
```

For a specific device:

```powershell
flutter devices
.\tool\run_fast.ps1 -Device <device-id>
```

## Fast daily workflow

Do **not** run `flutter clean` every time. It deletes caches and makes the next build slower.

```powershell
flutter pub get       # only after changing pubspec.yaml
flutter run --debug   # normal development
```

Use hot reload by pressing `r` in the terminal. Use hot restart with `R`.

## Quality checks

```powershell
.\tool\check.ps1
```

## Android configuration

`android/local.properties` is intentionally excluded because it contains computer-specific paths. Flutter normally creates it automatically. A template is available at `android/local.properties.example`.

Release signing uses `android/key.properties` when it exists. Without it, local release builds fall back to debug signing so development is not blocked. Never publish a debug-signed build to an app store.

## API configuration

Before testing uploads, artist tools, remittance, events, or music, verify the API base URLs and backend routes used by the relevant services in `lib/`. HTTP 403/405/500 responses are backend authorization, routing, or server errors rather than Flutter SDK installation errors.
