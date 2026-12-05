# Requirements and evidence

The individual submission owner is Arsench1kk. See the [compliance matrix](compliance.md) for course criteria and the [verification report](verification.md) for check outputs.

## Lab 02

| ID | Status | Component | Evidence or remaining check |
| --- | --- | --- | --- |
| R1 | verified | TEAM.md | TEAM.md names Arsench1kk as owner of all three features, shared code, tests and release. Second owner/reviewer clauses are N/A for the approved solo format. |
| R2 | not applicable | GitHub Pull Requests | Instructor-approved individual submission. Partner PR review and partner approval do not apply; no fictitious reviews were created. |
| R3 | implemented / partial evidence | git shortlog -sn, git log | Real implementation history is tracked as an individual project. The pair-contribution percentage is N/A. |
| R4 | implemented / partial evidence | CHANGELOG.md, GitHub Releases | CHANGELOG matches both prepared local APK versions. Published release page comparison is pending. |
| R5 | verified | lib/core/api/api_client.dart, test/core/api/api_client_test.dart | ApiClient status, JSON, socket and ten-second timeout covered by API tests. HTTPS is default; the debug mock exception is limited to loopback or Android host alias. |
| R6 | verified | lib/core/api/api_exception.dart, api_message.dart | Sealed exception parts and exhaustive apiMessage switch compile under the analyzer. |
| R7 | verified | LocationsRepository, CommutesRepository, фейки | Location/commute interfaces, deterministic error-injectable fakes and HTTP repositories exist. Account uses explicit demo login and real device storage in both runtime modes. |
| R8 | verified | HttpCommutesRepository, коллекция Newman | CRUD in HttpCommutesRepository; Postman and Android debug verified create/read/update/delete on JSON Server. |
| R9 | verified | lib/core/api/api_client.dart, lib/core/storage/secure_store.dart | MockClient verifies the public request has no token, the private request has Bearer and redirects are disabled. |
| R10 | verified | tool/check_layers.sh | tool/check_layers.sh exits successfully without output. |
| R11 | implemented / partial evidence | lib/core/api/api_client.dart | Debug-only sanitized method/path/status/duration in ApiClient. Separate captured release log comparison is pending. |
| R12 | verified | LocationsNotifier, CommuteFormScreen | A test resolves an older search after a newer one and disposes a notifier mid-flight; Flutter tests also exercise navigation after awaited writes. |
| R13 | verified | Place, GeoPoint, CommutePlan, модели Account | Place, GeoPoint, CommutePlan and AccountSettings round-trip in model tests. GeoPoint parses a nested object. |
| R14 | verified | Фабрики моделей, lib/core/api/json_fields.dart | Model tests cover integer coordinates, nullable names and notes, and malformed local dates. |
| R15 | verified | lib/core/api/json_fields.dart, HTTP-репозитории | Photon typed error test checks resource and OSM field. Commute field tests identify invalid model fields; its repository uses the same resource boundary. |
| R16 | verified | CommutePlan.runsOn, CommutesNotifier | CommutePlan.runsOn has recurrence tests; CommutesNotifier.plansOn builds the weekly view. |
| R17 | verified | LocationsNotifier, CommutesNotifier, AccountNotifier | One notifier per feature accepts interfaces and has no BuildContext or Navigator. |
| R18 | verified | Списки, обработчики формы, badge | watch and select are in build, and read is in callbacks. CommuteBadge comments on restricted rebuilds. |
| R19 | implemented / partial evidence | main.dart, core/env.dart | main.dart selects the implementations, full fake widget flow passed. See device evidence for offline installation scope. |
| R20 | verified | SettingsStore, AccountNotifier, main.dart | main initializes SettingsStore and session before runApp. Storage and account tests cover restoration. |
| R21 | verified | LocationsScreen, CommutesScreen, ResourceView | Both lists share ResourceView, with loading, error/Retry, empty/action and data. Widget tests cover both Retry paths. |
| R22 | verified | Photon, LocationsNotifier, LocationsScreen | Live Photon search plus debounce/race tests. RefreshIndicator is attached to results. |
| R23 | verified | CommuteFormScreen, CommutesNotifier, CommutesScreen | Android debug and Flutter widget tests exercise the collection. Device HTTP create/update/delete and test confirmation are recorded. |
| R24 | verified | CommuteFormScreen и тест формы | Form states contain controllers disposed with the screen, field validators, date picker, category dropdown, scroll and keyboard dismissal. |
| R25 | implemented / partial evidence | CommuteFormScreen, PopScope и callback маршрута | PopScope and typed form result are implemented. Widget tests exercise successful edit and deletion; independent dirty and clean Back checks remain. |
| R26 | implemented / partial evidence | CommutesNotifier, экран формы, DevTools | Automated one-POST guard verified with a pending response. See verification report for device network profiling status. |
| R27 | implemented / partial evidence | LocationsScreen, LocationDetailsScreen, url_launcher | Catalogue wide-grid test at 600+ and HTTPS link handling implemented. Native launch of every OSM type is unverified. |
| R28 | verified | RouteNames, main.dart, auth gate | Route constants and automatic back navigation. Auth widget test verifies catalogue is the signed-in entry. |
| R29 | verified | lib/core/storage/secure_store.dart, AccountNotifier | Secure storage tests cover restart and deletion, auth gate test covers 401. |
| R30 | implemented / partial evidence | lib/core/storage/catalogue_cache.dart, HttpLocationsRepository | Repository cache tests cover file reopen, correct query and stale fallback. See the device replay evidence for the final cache fix. |
| R31 | implemented / partial evidence | SettingsScreen, AndroidManifest.xml, Info.plist | Camera-on-tap, permission branches, Android manifest and iOS usage text implemented. Physical camera status and permanent denial are not fully exercised. |
| R32 | verified | lib/core/storage/settings_store.dart, тест Account | DeviceStorage test creates a reopened SettingsStore and verifies durable photo bytes after removal of the original. |
| R33 | verified | pubspec.yaml, pubspec.lock, docs/packages.md | docs/packages.md covers pinned direct packages and pubspec.lock is in the submission files. |
| R34 | verified | lib/, test/, анализ структуры | Source structure audit checks feature/core boundaries, one class per file including library parts, no utils.dart and build methods at most 60 lines. |
| R35 | implemented / partial evidence | test/core, test/features | Offline suite covers typed parsing, mocks, both Retry screens and notifier outcomes. Use wall time in the verification report to audit the strict Lab 2 ten-second threshold. |
| R36 | implemented / partial evidence | Тесты модели, формы и notifier | Core validation and async guard tests pass. An additional targeted test is needed for any new rule claimed on defence day. |
| R37 | verified | analysis_options.yaml, README.md | Analyzer and formatter outputs in verification report; lint options enable unawaited_futures and avoid_print. |
| R38 | verified | docs/trace.md, ApiClient debug log | Actual Dart TypeError, first app frame and column recorded in docs/trace.md. |
| R39 | verified | pubspec.yaml, android/app/build.gradle.kts | apksigner/aapt evidence records kz.arsench1kk.birge_commute_planner and v1.1.0 build 2. SDK and version fields come from Flutter. |
| R40 | implemented / partial evidence | android/key.properties локально, публичный сертификат в docs | Both local APK signatures verified with an existing owner-controlled course upload certificate. A new dedicated key and external backup are pending if required by the instructor. |
| R41 | verified | core/env.dart, env/prod.json, AboutScreen | Env contains dart-define flags. env/prod.json and installed About expose metadata; release has no developer host switch. |
| R42 | verified | Android/iOS, будущие бренд-ассеты | Built app contains native BIRGE brand icon and splash, camera and internet declarations. iOS Xcode configuration contains a camera usage string. |
| R43 | blocked on external evidence | Release builds, архив символов, устройство | Signed split obfuscated ARM64 files and symbols are local. Physical Android and mobile-data installation are pending. |
| R44 | blocked on external evidence | GitHub Releases, README checklist | Local v1.0.0 and v1.1.0 assets are prepared. Actual GitHub Releases and official fourteen-box wording are pending. |
| R45 | implemented / partial evidence | README.md | README has screenshots, commands, architecture, real count, individual owner and decisions. GitHub release proof is pending. |

## Final Project

| ID | Status | Component | Evidence or remaining check |
| --- | --- | --- | --- |
| F1 | verified | lib/features, test/features, TEAM.md | Three feature directories with models, repositories, notifiers, widgets and tests. All are owned by Arsench1kk. |
| F2 | verified | RouteNames, первый вход и все screens | All nine screens have a reachable route or shell tab. In-session catalogue and form lead to creation; empty Home/My Commutes offer a new plan. |
| F3 | verified | Account, SecureStore, auth gate | Auth tests cover initial validation, restored session and removal after 401. |
| F4 | verified | LocationsNotifier, Photon q и bbox | Photon server-side query was verified; widget/notifier tests cover the debounce and superseded response. |
| F5 | verified | CommuteDetails, тест join | CommuteDetails.join is exercised for both matches and a missing location or conflicting OSM type. |
| F6 | implemented / partial evidence | LocationsScreen, My Commutes, ThemeData | Both list layouts switch at 600 logical px, and the theme supports dark. Use device evidence for maximum font and rotation coverage. |
| F7 | verified | Форма, ResourceView, CommutesNotifier | Destructive actions confirm, forms validate and async controls expose busy state. Confirmed delete and Retry have widget tests. |
| F8 | verified | TEAM.md, Photon, JSON Server, API layer | Live Photon and JSON Server tested with HTTPS public catalogue plus local debug CRUD, named in TEAM.md. |
| F9 | implemented / partial evidence | CatalogueCache, оба репозитория и экраны | Offline catalogue fallback and honest collection error/Retry are tested; final Android device coverage is in the verification report. |
| F10 | implemented / partial evidence | ApiClient, экранные сообщения, auth gate | Transport maps 401/404/other 4xx/5xx/connection/invalid JSON with UI messages. Widget tests cover 401, 503 and disconnect; checks of all typed errors in Android UI remain. |
| F11 | verified | main.dart, Env.useFakes, FakeRepository | Defence APK and fake flow tests exercise deterministic repositories. Login and device settings remain local. |
| F12 | verified | test/core, test/features, тест auth gate | At least 15 tests pass with widgets for Locations, Commutes and Account gate. Elapsed times are recorded separately. |
| F13 | verified | analysis_options.yaml, tool/check_layers.sh, lib/ | Clean format, analyzer, layer check and source audit. Smoke tests exercise debug state transitions. |
| F14 | verified | docs/decisions.md | Eleven owner-attributed decisions and rejected alternatives in docs/decisions.md and README. |
| F15 | blocked on external evidence | GitHub Releases, CHANGELOG.md, pubspec.yaml | Both genuine local signed versioned APKs exist. Week-15 milestone sign-off and published GitHub release pages are unverified. |
| F16 | implemented / partial evidence | APK, подпись, символы, release checklist | Local signed split APKs, icons, splash and symbols are ready. Some official fourteen checklist proofs remain external. |
| F17 | blocked on external evidence | Телефон и docs/screenshot_about_release.png | Android emulator can show About for the signed build. Physical handset and mobile-data check are pending. |
| F18 | implemented / partial evidence | README.md, четыре скриншота, запись около двух минут | README and four real app screenshots are present. See the recording link and verification report for final video and publication evidence. |
