# Verification report

The checks below were recorded on the local baseline before the planned switch to a pair. The instructor approved the topic. Pair-format confirmation, ownership agreement, partner review and contribution evidence are tracked in [TEAM.md](../TEAM.md). The [compliance matrix](compliance.md) and [evidence tracker](requirements.md) cover all 63 IDs.

## Live API evidence

Postman Newman executed two Photon searches and seven JSON Server CRUD requests against a disposable store. Tests checked nested GeoJSON, numeric coordinates, stable place keys, creation, update, persisted read-back, removal and HTTP 404 after removal. [Transcript](newman-run.txt)

The default Dart user agent received 403 from Photon during Android verification. The explicit BIRGE academic application identifier returned 200 and the updated APK populated the catalogue.

## Release boundaries

The Android tests use an emulator and synthetic data. The signed defence APKs are public and run with deterministic fakes. The online release path requires a reachable HTTPS CRUD origin. R43 and F17 require a physical Android and a mobile-data check. The instructor's official fourteen checklist items are pending.

## Published Android APKs

| Release | Build | ABI | Git tag target |
| --- | --- | --- | --- |
| [v1.0.0](https://github.com/Arsench1kk/birge-commute-planner/releases/tag/v1.0.0) | 1 | arm64-v8a | `91c7d22`, the earliest available source snapshot |
| [v1.1.0](https://github.com/Arsench1kk/birge-commute-planner/releases/tag/v1.1.0) | 2 | arm64-v8a | `caff6b6` |
| [v1.2.0](https://github.com/Arsench1kk/birge-commute-planner/releases/tag/v1.2.0) | 3 | arm64-v8a | `48d429b`, defence and catalogue preview variants |

The APK manifests and native libraries confirm the build numbers and the ARM64 ABI. The v1.0.0 and v1.1.0 downloads passed a byte-for-byte comparison against their local files.

GitHub Actions built the unsigned v1.2.0 APKs from `48d429b` with a separate ARM64 symbol file per variant. Both were signed on the Mac. Android Build Tools confirmed version 1.2.0, build 3 and ARM64. The package ID and signing certificate match the earlier release. Symbols are archived locally by variant. The catalogue preview uses the public Photon service and keeps trip changes in memory for the current launch. Physical Android installation remains pending. [Build run](https://github.com/Arsench1kk/birge-commute-planner/actions/runs/48293204969) · [APK SHA-256](android-apk-sha256.txt)

## Final Flutter checks

The source after v1.1.0 passed 42 tests, formatting, static analysis and the layer check. The added tests cover saving a return trip as a second record, searching the demo street catalogue and retaining a house number in live and cached Photon responses. The live request was checked with MockClient. Direct Photon requests from this Mac timed out during this update.

- `flutter analyze --no-pub` reported **No issues found**.
- `dart format --output=none --set-exit-if-changed .` reported **73 files, 0 changed**.
- `./tool/check_layers.sh` completed with empty output. A separate structure scan found one class per file and a longest widget build of 55 lines.
- `flutter test --no-pub -r expanded` passed **39 tests**. The final full-suite run measured **9.67 seconds** wall-clock. The focused 31-test Lab 02 set took **6.74 seconds** before the additional 404 route test. The suite covers auth gate/401, real model contracts through MockClient, Retry logic, dirty-form navigation, cache recovery, large text and confirmed deletion. [Test transcript](flutter-tests.txt)
- Android debug on the final source loaded Photon results, created a trip using both catalogued places, displayed their joined details, edited it, confirmed deletion and recovered the catalogue on an airplane-mode cold start. The app retained the demo session. [Offline screenshot](offline.png)
- The signed Android build remained navigable at 200% text size. The catalogue and commute list were also opened in landscape. [Large text](large-text.png) · [Wide catalogue](wide-catalogue.png) · [Wide commutes](wide-commutes.png)
- The iOS simulator build completed and opened the login screen. This is the iOS smoke boundary.
- The additional cache case preserves eight recent query responses, serializes concurrent updates, and reads the legacy single-query format. A regression test reopens the cache after two concurrent writes.

## Audit boundary

The source, native assets and test evidence are published in the [submission repository](https://github.com/Arsench1kk/birge-commute-planner). The v1.0.0 APK was built before the initial Git commit. Its release page discloses that the tag points to the earliest available snapshot, which already has version 1.1.0 in pubspec. The APK and symbols are the original milestone artifacts. The build timestamp records preparation. Week-15 sign-off remains unverified.

The OpenStreetMap action handed off the expected node URL to the Android WebView handler. The handler displayed a DNS error while loading the remote page. The app-level hand-off and URL are observable. Rendering the external page requires network access in that handler.

## Before defence

- Confirm the pair format with the instructor and the ownership split with both members. Record actual PR reviews and the final contribution breakdown.
- Provide or configure a dedicated HTTPS mock origin with the verified `/commute-plans` contract.
- Install the online release APK on physical Android and use mobile data. Physical Android proof can be recorded on a borrowed device.
- Obtain the exact official fourteen checklist items and any required Postman Desktop screenshot for each API.
- Confirm whether the instructor requires a new app-specific signing key and an off-device backup. The two prepared APKs use the existing course upload key.


## Installed signed defence APKs

- Installed v1.0.0 (1) and then v1.1.0 (2) from their ARM64 APK files with the emulator in airplane mode. The second launch retained the demo session and showed the fake catalogue.
- About in the installed final APK showed 1.1.0 (2), release, defence, and photon.komoot.io. [Android About](screenshot_about_release.png)
- Camera refusal kept the profile screen usable. [Permission smoke](camera-denial.png) · [Weekly schedule](week.png) · [iOS login](ios-login.png)
- Both APK signatures and certificate digests passed apksigner verification using the existing owner-controlled course key. [Certificate](upload-certificate.txt) · [v1.0.0 signature](signed-v1.0.0.txt) · [v1.1.0 signature](signed-v1.1.0.txt) · [SHA-256](android-apk-sha256.txt)
- A rapid double input command on Android saved a single record in the disposable CRUD store. The automated pending-response test also observed one create. The final emulator run captured one POST through the Dart VM HTTP Network profiler used by DevTools. [Network evidence](network-double-tap.txt)

The main-flow video runs **1 minute 45 seconds**. It was captured from a signed v1.1.0 Android emulator build before the final 404 button-label adjustment in airplane mode and includes sign-in, planning around two selected places, schedule, deletion and About. [Recorded demo](main-flow.mp4)
