# Verification report

The instructor approved the topic and individual assessment. Team-only review and contributor-balance criteria are listed in [TEAM.md](../TEAM.md). The [compliance matrix](compliance.md) and [evidence tracker](requirements.md) cover all 63 IDs.

## Live API evidence

Postman Newman executed two Photon searches and seven JSON Server CRUD requests against a disposable store. Tests checked nested GeoJSON, numeric coordinates, stable place keys, creation, update, persisted read-back, removal and HTTP 404 after removal. [Transcript](newman-run.txt)

The default Dart user agent received 403 from Photon during Android verification. The explicit BIRGE academic application identifier returned 200 and the updated APK populated the catalogue.

## Release boundaries

The Android tests use an emulator and synthetic data. Defence APKs are signed local artifacts. The online release path requires a reachable HTTPS CRUD origin. R43 and F17 require a physical Android and a mobile-data check. GitHub publication and the instructor's official fourteen checklist items remain separate.

## Final Flutter checks

- `flutter analyze --no-pub` reported **No issues found**.
- `dart format --output=none --set-exit-if-changed .` reported **73 files, 0 changed**.
- `./tool/check_layers.sh` completed with empty output. A separate structure scan found one class per file and a longest widget build of 55 lines.
- `flutter test --no-pub -r expanded` passed **37 tests** with a measured wall time of **8.44 seconds**. The suite covers auth gate/401, real model contracts through MockClient, Retry logic, dirty-form navigation, cache recovery, large text and confirmed deletion. [Test transcript](flutter-tests.txt)
- Android debug on the final source loaded Photon results, created a trip using both catalogued places, displayed their joined details, edited it, confirmed deletion and recovered the catalogue on an airplane-mode cold start. The app retained the demo session. [Offline screenshot](offline.png)
- The iOS simulator build completed and opened the login screen. This is the iOS smoke boundary.
- The additional cache case preserves eight recent query responses, serializes concurrent updates, and reads the legacy single-query format. A regression test reopens the cache after two concurrent writes.

## Before defence

- Provide or configure a dedicated HTTPS mock origin with the verified `/commute-plans` contract.
- Install the online release APK on physical Android and use mobile data. The local user owns only an iPhone, so physical Android proof needs a borrowed device.
- Publish both releases from the submission repository under the approved channel. The local build timestamp records preparation, without a claim of timely week-15 sign-off.
- Obtain the exact official fourteen checklist items and any required Postman Desktop screenshot for each API.
- Confirm whether the instructor requires a new app-specific signing key and an off-device backup. The two prepared APKs use the existing course upload key.


## Installed signed defence APKs

- Installed v1.0.0 (1) and then v1.1.0 (2) from their ARM64 APK files with the emulator in airplane mode. The second launch retained the demo session and showed the fake catalogue.
- About in the installed final APK showed 1.1.0 (2), release, defence, and photon.komoot.io. [Android About](screenshot_about_release.png)
- Camera refusal kept the profile screen usable. [Permission smoke](camera-denial.png) · [Weekly schedule](week.png) · [iOS login](ios-login.png)
- Both APK signatures and certificate digests passed apksigner verification using the existing owner-controlled course key. [Certificate](upload-certificate.txt) · [v1.0.0 signature](signed-v1.0.0.txt) · [v1.1.0 signature](signed-v1.1.0.txt) · [SHA-256](android-apk-sha256.txt)
- A rapid double input command on Android saved a single record in the disposable CRUD store. The automated pending-response test also observed one create. The attempted Dart VM network-profile extraction did not complete, so DevTools evidence remains pending.
