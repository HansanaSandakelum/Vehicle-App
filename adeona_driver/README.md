# Adeona Driver

Android (and later iOS) app for the **driver** role of the Adeona Vehicle
Management System: assigned trips, fuel, expenses, 16-point inspection,
digital log sheet, GPS ping, automatic 5-minute location sharing and
complete trip.

Built with Flutter 3.50 · Riverpod · go_router · Dio. Package: `com.adeona.driver`.

---

## Run it

```bash
flutter pub get
flutter run                                  # demo mode (built-in sample data)
```

Demo login: `driver@adeona.lk` (or `driver`) / `driver123`

| Option (add to `flutter run` or `flutter build`) | What it does |
|---|---|
| `--dart-define=USE_MOCK=false` | Use the **real server** instead of sample data |
| `--dart-define=BASE_URL=https://xxx.trycloudflare.com` | Change the server address (no code edit) |
| `--dart-define=GPS_INTERVAL_SECONDS=30` | Faster location sharing, **for testing only** |
| `--dart-define=APP_VERSION=1.0.1` | Version text on the Profile screen |

The default server address is in `lib/core/config/app_config.dart`.

## Test

```bash
flutter analyze      # must say "No issues found!"
flutter test         # unit tests
```

## Build a release APK

```bash
flutter build apk --release --split-per-abi --dart-define=USE_MOCK=false
```

Output in `build/app/outputs/flutter-apk/`:

| File | For |
|---|---|
| `app-arm64-v8a-release.apk` | **Almost all phones from the last ~8 years.** Use this one. |
| `app-armeabi-v7a-release.apk` | Very old / very cheap phones |
| `app-x86_64-release.apk` | Emulators |

For Google Play, build an App Bundle instead: `flutter build appbundle --release --dart-define=USE_MOCK=false`

Before each release, raise `version:` in `pubspec.yaml` (e.g. `1.0.0+1` → `1.0.1+2`).

## Signing key (important)

Release builds are signed with the upload key:

- Keystore: `D:\Adeona Office\Vehicle App\keys\adeona-driver-upload.jks` (outside the project on purpose)
- Passwords: `android/key.properties` (ignored by git)

**Back up both files somewhere safe (e.g. a password manager or a secure drive).**
If they are lost you cannot publish updates to the same Google Play listing.
Never commit them or send them by email or chat.

If `key.properties` is missing (e.g. a new PC), release builds fall back to
the debug key: fine for testing, NOT for distribution.

## Change the icon / splash

Replace the 1024×1024 PNGs in `assets/branding/`, then:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Connecting the real API

Every place that guesses the API is marked **`⚠️ TODO(api)`**. Search the project for `TODO(api)`.

1. Paths → `lib/core/config/api_endpoints.dart`
2. JSON field names → each feature's `data/models/*.dart` (`fromJson` / `toJson`)
3. Request details → each feature's `data/repository/*_repository.dart` (`Api…Repository`)

Screens don't need to change: each feature has a `Mock…Repository` and an
`Api…Repository` behind the same interface, picked by `USE_MOCK`.

## Project structure (feature-first)

```
lib/
  core/        config, network (Dio, errors), storage, theme, router, widgets, utils, location
  features/
    auth/        login, session, splash
    trips/       home (tabs, live banner), trip details, complete trip
    fuel/        log fuel + slip photo
    expenses/    expense + up to 5 receipts
    inspection/  16-point vehicle-out inspection
    log_sheet/   journeys, fuel, expenses
    gps/         GPS ping + background tracking service
    profile/     driver details, battery setting, logout
```

## Android notes

- Background tracking = foreground service (`foregroundServiceType="location"`)
  with a permanent notification. Needs location "While using the app" plus
  notification permission. Background-location permission is **not** used.
- On Xiaomi / Oppo / Vivo / Huawei / Samsung phones, drivers should set the app
  to **Unrestricted** battery use (the app asks once; also in Profile → Background battery use).
