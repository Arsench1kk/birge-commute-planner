# BIRGE Commute Planner · Flutter course project

Find two places in Almaty, save a recurring commute and check the weekly schedule. This standalone Flutter project explores the passenger experience. The [native iOS apps and thesis project](https://github.com/Arsench1kk/birge-ios) live in a separate repository.

## Try the Android demo

The [v1.2.0 release](https://github.com/Arsench1kk/birge-commute-planner/releases/tag/v1.2.0) offers two ARM64 builds. Choose the **Defence** build to try the app offline or the **Catalogue preview** build to search online with Photon. The [v1.2.0 source](https://github.com/Arsench1kk/birge-commute-planner/tree/v1.2.0) includes return trips and directions. The setup instructions below apply to this branch.

The [location repository](lib/features/locations/http_locations_repository.dart) saves successful searches and can return a matching cached result when a request fails.

<img src="docs/catalogue.png" alt="Live catalogue" width="220"> <img src="docs/form.png" alt="Commute form" width="220"> <img src="docs/commutes.png" alt="My Commutes" width="220"> <img src="docs/details.png" alt="The saved commute and its two locations" width="220">

## Run

Use Flutter 3.47.2 and Dart 3.13.2.

```sh
flutter pub get --offline
flutter run --no-pub --dart-define=USE_FAKES=true
```

Demo login is `commute@example.com` / `birge2026`. In fake mode, edits last for the current launch. The demo token and device settings persist separately.

For Photon and real CRUD through the local mock, start `./tool/mock.sh` in another terminal, then run:

```sh
flutter run --dart-define-from-file=env/local.android.json
```

Use `env/local.ios.json` for the iOS simulator. The app appends `/commute-plans` to the configured CRUD origin. Use synthetic data with a dedicated mock instance.

## Architecture

1. `main.dart` resolves device storage and selects runtime repositories.
2. Locations searches Photon, parses GeoJSON and falls back to a matching cached result.
3. Commutes uses real or fake CRUD and joins two places into a commute detail model.
4. Account restores session and settings, while screens subscribe to three feature notifiers through Provider.
5. ApiClient maps statuses, enforces a ten-second timeout and scopes Bearer to the authorized origin.

## Verify

```sh
flutter analyze --no-pub
dart format --output=none --set-exit-if-changed .
./tool/check_layers.sh
flutter test --no-pub -r expanded
```

The final run passed 39 tests in 9.67 seconds. Static analysis, formatting and the layer check were clean.

[Recorded demo from the signed Android APK](docs/main-flow.mp4) · [Verification report](docs/verification.md) · [63-row audit](docs/compliance.md) · [Postman collection](docs/birge-commute.postman_collection.json) · [Newman run](docs/newman-run.txt) · [Package decisions](docs/packages.md)

## Author

| Student | Ownership | Format |
| --- | --- | --- |
| Arsench1kk | Locations, Commutes, Account, shared code, verification, documentation and release | Individual |

[Proposal](PROPOSAL.md) · [Ownership and workflow](TEAM.md) · [Defence guide in Russian](docs/defence/01_project_overview.md)

## Decisions

1. Photon searches a bounded area. The evaluated Overpass endpoints returned errors. — Arsench1kk
2. JSON Server provides complete CRUD without expanding the commercial Vapor contract. — Arsench1kk
3. The passenger scope covers personal planning. Dispatch and reservations belong to the commercial service. — Arsench1kk
4. Demo credentials allow an offline defence. SMS would add a network dependency. — Arsench1kk
5. Three Provider notifiers keep feature state independent. A global state would couple lifecycles. — Arsench1kk
6. main.dart selects fakes. Branching in screens would make fake mode harder to verify. — Arsench1kk
7. Two ApiClient instances scope authorization. A global token header could expose the demo token to Photon. — Arsench1kk
8. The detail model joins composite OSM identifiers. Place names can repeat. — Arsench1kk
9. Local calendar dates and times preserve the schedule. UTC instants would change arrival times across device time zones. — Arsench1kk
10. Secure storage, preferences and Documents hold different values. A single preferences dump would mix sensitive values with photo data. — Arsench1kk
11. The file cache handles connection failures. Showing it on every failure would hide 503s and parsing errors. — Arsench1kk

[Decision register](docs/decisions.md)

## Build signed Android APKs

Put the owner's signing properties in the ignored `android/key.properties`. The defence build uses the offline repositories.

```sh
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=releases/1.1.0+2/symbols \
  --dart-define-from-file=env/defence.json
```

For an online release, use `--dart-define-from-file=env/prod.json` and pass the managed endpoint via `--dart-define=CRUD_ORIGIN=...`. [Changelog](CHANGELOG.md) · [Signing and builds](docs/verification.md)

### Pre-release checklist

The instructor's official wording is pending. This version tracks the proof collected locally.

- [x] Reverse-domain application ID and Flutter SDK defaults. [Gradle configuration](android/app/build.gradle.kts)
- [x] Version and build number in [pubspec](pubspec.yaml).
- [x] Signing inputs ignored by Git. [Ignore rules](.gitignore)
- [x] Owner's upload key used for local signing. [Certificate](docs/upload-certificate.txt) · [APK verification](docs/signed-v1.1.0.txt)
- [ ] Off-device key backup.
- [x] [Production](env/prod.json) and [defence](env/defence.json) presets.
- [x] Photon and local CRUD contract verified. [Newman transcript](docs/newman-run.txt)
- [x] About shows package and environment metadata. [Installed release](docs/screenshot_about_release.png)
- [x] Environment constants centralized in [Env](lib/core/env.dart).
- [x] Adaptive icon, Android 12 splash, app label and network/camera declarations. [Brand assets](assets/brand) · [Android manifest](android/app/src/main/AndroidManifest.xml)
- [x] Split ARM64 APK and obfuscation symbols prepared per version. [APK digests](docs/android-apk-sha256.txt) · [Verification report](docs/verification.md)
- [x] [v1.2.0 Android ARM64 builds](https://github.com/Arsench1kk/birge-commute-planner/releases/tag/v1.2.0) uploaded to GitHub Releases.
- [x] Analyzer, formatter, offline tests and layer check. [Test transcript](docs/flutter-tests.txt) · [Verification report](docs/verification.md)
- [ ] Release install on physical Android and CRUD over mobile data.
