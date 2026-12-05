# Compliance matrix — final implementation

Individual format and topic confirmed by the instructor through Arsench1kk. **Verified** means there is implementation and a recorded check. **Partial** means evidence is limited to implementation, automated tests or a subset of the required run. **External** means submission evidence needs the student's device, account or instructor. **N/A** is only for a pair-only requirement.

Primary evidence: [verification report](verification.md), [Flutter test output](flutter-tests.txt), [Postman Newman](newman-run.txt), [Android signatures](signed-v1.1.0.txt). The student owns the applicable parts of every row.

## Lab 02 requirements inherited by the final project

| ID | Requirement | Implementation and acceptance evidence | Owner | Status |
| --- | --- | --- | --- | --- |
| R1 | TEAM.md, four sections, feature and folder owners | TEAM.md names Arsench1kk as owner of all three features, shared code, tests and release. Second owner/reviewer clauses are N/A for the approved solo format. | Arsench1kk | Verified |
| R2 | Peer-reviewed PRs to main | Instructor-approved individual submission. Partner PR review and partner approval do not apply; no fictitious reviews were created. | Arsench1kk | N/A |
| R3 | Commit balance and meaningful messages | Genuine implementation commits use the configured solo identity. The pair-contribution percentage is N/A. | Arsench1kk | Verified |
| R4 | Changelog matches releases | CHANGELOG matches both prepared local APK versions. Published release page comparison is pending. | Arsench1kk | Partial |
| R5 | One ApiClient type, HTTPS, timeout, status mapping, safe decode | ApiClient status, JSON, socket and ten-second timeout covered by API tests. HTTPS is default; the debug mock exception is limited to loopback or Android host alias. | Arsench1kk | Verified |
| R6 | Sealed errors and exhaustive UI mapping | Sealed exception parts and exhaustive apiMessage switch compile under the analyzer. | Arsench1kk | Verified |
| R7 | Interface, HTTP and fail-on-demand fake per resource | Location/commute interfaces, deterministic error-injectable fakes and HTTP repositories exist. Account uses explicit demo login and real device storage in both runtime modes. | Arsench1kk | Verified |
| R8 | Full REST CRUD and status codes | CRUD in HttpCommutesRepository; Postman and Android debug verified create/read/update/delete on JSON Server. | Arsench1kk | Verified |
| R9 | Bearer from secure storage, hidden from UI and data repositories | MockClient verifies the public request has no token, the private request has Bearer and redirects are disabled. | Arsench1kk | Verified |
| R10 | HTTP imports stay inside allowed layers | tool/check_layers.sh exits successfully without output. | Arsench1kk | Verified |
| R11 | Debug-only API request logs | Debug-only sanitized method/path/status/duration in ApiClient. Separate captured release log comparison is pending. | Arsench1kk | Partial |
| R12 | Leave mid-flight safely | A test resolves an older search after a newer one and disposes a notifier mid-flight; Flutter tests also exercise navigation after awaited writes. | Arsench1kk | Verified |
| R13 | Immutable JSON models and nested catalogue model | Place, GeoPoint, CommutePlan and AccountSettings round-trip in model tests. GeoPoint parses a nested object. | Arsench1kk | Verified |
| R14 | Numeric conversion, optional fields and date parsing | Model tests cover integer coordinates, nullable names and notes, and malformed local dates. | Arsench1kk | Verified |
| R15 | Bad fields map to BadResponseException | Photon typed error test checks resource and OSM field. Commute field tests identify invalid model fields; its repository uses the same resource boundary. | Arsench1kk | Verified |
| R16 | Derived value in a model or state | CommutePlan.runsOn has recurrence tests; CommutesNotifier.plansOn builds the weekly view. | Arsench1kk | Verified |
| R17 | One injected ChangeNotifier per feature | One notifier per feature accepts interfaces and has no BuildContext or Navigator. | Arsench1kk | Verified |
| R18 | Provider watch, read and select | watch and select are in build, and read is in callbacks. CommuteBadge comments on restricted rebuilds. | Arsench1kk | Verified |
| R19 | Composition root and complete fake mode | main.dart selects the implementations, full fake widget flow passed, and both signed APKs launched with the emulator in airplane mode. | Arsench1kk | Verified |
| R20 | Preferences loaded before runApp | main initializes SettingsStore and session before runApp. Storage and account tests cover restoration. | Arsench1kk | Verified |
| R21 | Shared four-state list components | Both lists share ResourceView, with loading, error/Retry, empty/action and data. Widget tests cover both Retry paths. | Arsench1kk | Verified |
| R22 | Server-side catalogue filtering and pull-to-refresh | Live Photon search plus debounce/race tests. RefreshIndicator is attached to results. | Arsench1kk | Verified |
| R23 | UI create, edit, confirmed delete and server response | Android debug and Flutter widget tests exercise the collection. Device HTTP create/update/delete and test confirmation are recorded. | Arsench1kk | Verified |
| R24 | Validated keyboard-safe form | Form states contain controllers disposed with the screen, field validators, date picker, category dropdown, scroll and keyboard dismissal. | Arsench1kk | Verified |
| R25 | PopScope and saved form result | Widget tests exercise clean Back, dirty confirmation, successful typed edit and confirmed deletion. | Arsench1kk | Verified |
| R26 | Busy controls and one request per action | Automated one-POST guard with a pending response and one actual POST captured in the Android Dart VM HTTP Network profiler after two taps. | Arsench1kk | Verified |
| R27 | Grid from 600 px and external links | Catalogue wide-grid test at 600+ and HTTPS link handling implemented. Unit tests cover typed URLs. Android handed off the OSM node URL; the external browser reported a DNS error loading the page. | Arsench1kk | Partial |
| R28 | Standard navigation and initial route | Route constants and automatic back navigation. Auth widget test verifies catalogue is the signed-in entry. | Arsench1kk | Verified |
| R29 | Secure token and restart/sign-out | Secure storage tests cover restart and deletion, auth gate test covers 401. | Arsench1kk | Verified |
| R30 | Documents cache and dedicated offline state | Tests cover cache reopen and matching query. Android debug returned the cached catalogue after disabling connectivity and restarting. | Arsench1kk | Verified |
| R31 | On-demand camera permissions | Camera-on-tap, permission branches, Android manifest and iOS usage text implemented. Physical camera status and permanent denial are not fully exercised. | Arsench1kk | Partial |
| R32 | Durable photo and settings | DeviceStorage test creates a reopened SettingsStore and verifies durable photo bytes after removal of the original. | Arsench1kk | Verified |
| R33 | Package verdicts and committed lockfile | docs/packages.md covers pinned direct packages and pubspec.lock is in the submission files. | Arsench1kk | Verified |
| R34 | Folder and build-method conventions | Source structure audit checks feature/core boundaries, one class per file including library parts, no utils.dart and build methods at most 60 lines. | Arsench1kk | Verified |
| R35 | Ten timed offline tests and specified coverage | Thirty-nine tests passed in 9.67 seconds; the earlier targeted 31-test subset passed in 6.74 seconds, covering model parsing, MockClient, data/offline notifier behaviour and Retry in both lists. | Arsench1kk | Verified |
| R36 | Test each defended rule | Core validation and async guard tests pass. An additional targeted test is needed for any new rule claimed on defence day. | Arsench1kk | Partial |
| R37 | Analyzer, format and README outputs | Analyzer and formatter outputs in verification report; lint options enable unawaited_futures and avoid_print. | Arsench1kk | Verified |
| R38 | Diagnostic logging and annotated crash | Actual Dart TypeError, first app frame and column recorded in docs/trace.md. | Arsench1kk | Verified |
| R39 | Android identity and version bump | apksigner/aapt evidence records kz.arsench1kk.birge_commute_planner and v1.1.0 build 2. SDK and version fields come from Flutter. | Arsench1kk | Verified |
| R40 | Signed with own key, public certificate evidence | Both local APK signatures verified with an existing owner-controlled course upload certificate. A new dedicated key and external backup are pending if required by the instructor. | Arsench1kk | Partial |
| R41 | One Env, production preset, About | Env contains dart-define flags. env/prod.json and installed About expose metadata; release has no developer host switch. | Arsench1kk | Verified |
| R42 | Adaptive icon and Android 12 splash | Built app contains native BIRGE brand icon and splash, camera and internet declarations. iOS Xcode configuration contains a camera usage string. | Arsench1kk | Verified |
| R43 | Split obfuscated APK, versioned symbols, real device | Signed split obfuscated ARM64 files and symbols are local. Physical Android and mobile-data installation are pending. | Arsench1kk | External |
| R44 | Two GitHub Releases and fourteen checks | Local v1.0.0 and v1.1.0 assets are prepared. Actual GitHub Releases and official fourteen-box wording are pending. | Arsench1kk | External |
| R45 | Complete README with decisions | README contains four screenshots, real/fake run commands, five architecture lines, actual test count, solo ownership and eleven attributed decisions. | Arsench1kk | Verified |

## Final Project additions

| ID | Requirement | Implementation and acceptance evidence | Owner | Status |
| --- | --- | --- | --- | --- |
| F1 | Three end-to-end features with owners | Three feature directories with models, repositories, notifiers, widgets and tests. All are owned by Arsench1kk. | Arsench1kk | Verified |
| F2 | Seven or more reachable screens | All nine screens have a reachable route or shell tab. In-session catalogue and form lead to creation; empty Home/My Commutes offer a new plan. | Arsench1kk | Verified |
| F3 | Full auth gate and 401 | Auth tests cover initial validation, restored session and removal after 401. | Arsench1kk | Verified |
| F4 | Server-side pagination or debounced search | Photon server-side query was verified; widget/notifier tests cover the debounce and superseded response. | Arsench1kk | Verified |
| F5 | Tested join at model level | CommuteDetails.join is exercised for both matches and a missing location or conflicting OSM type. | Arsench1kk | Verified |
| F6 | Two adaptive screens, theme and largest font | LayoutBuilder switches both lists at 600 logical px. Android smoke covered dark theme, 200% font and landscape; a widget test covers 2x narrow text. | Arsench1kk | Verified |
| F7 | Confirmation, busy, states, validation | Destructive actions confirm, forms validate and async controls expose busy state. Confirmed delete and Retry have widget tests. | Arsench1kk | Verified |
| F8 | Public catalogue and REST CRUD with named origins | Live Photon and JSON Server tested with HTTPS public catalogue plus local debug CRUD, named in TEAM.md. | Arsench1kk | Verified |
| F9 | Offline and recovery for both resources | Android airplane-mode cold boot restores the cached catalogue. Widget tests cover the collection offline message and successful Retry. | Arsench1kk | Verified |
| F10 | Specific error outcomes | Transport maps 401/404/other 4xx/5xx/connection/invalid JSON with UI messages. Widget tests cover 401, 404 with return action, 503 and disconnect; checks of all typed errors in Android UI remain. | Arsench1kk | Partial |
| F11 | Entire fake-mode demo | Defence APK and fake flow tests exercise deterministic repositories. Login and device settings remain local. | Arsench1kk | Verified |
| F12 | Fifteen timed offline tests, feature widgets and gate | All 39 tests pass in 9.67 seconds including widget tests for the three features and auth gate. | Arsench1kk | Verified |
| F13 | Formatting, lint and structure | Clean format, analyzer, layer check and source audit. Smoke tests exercise debug state transitions. | Arsench1kk | Verified |
| F14 | 10–15 decisions with owner and rejected alternative | Eleven owner-attributed decisions and rejected alternatives in docs/decisions.md and README. | Arsench1kk | Verified |
| F15 | Milestone and final release | Both genuine local signed versioned APKs exist. Week-15 milestone sign-off and published GitHub release pages are unverified. | Arsench1kk | External |
| F16 | Signed release identity, symbols and checklist | Local signed split APKs, icons, splash and symbols are ready. Some official fourteen checklist proofs remain external. | Arsench1kk | Partial |
| F17 | Real Android and release About screenshot | The installed Android emulator release shows 1.1.0 (2), release, defence and catalogue host. Physical handset and mobile-data check are pending. | Arsench1kk | External |
| F18 | Standalone README plus two-minute walkthrough | README includes four Android screenshots, reproducible commands, architecture, test count, authorship and decisions. The 1:45 main-flow recording was captured on a signed v1.1.0 build. | Arsench1kk | Verified |

## Individual submission and external acceptance

- R2 partner review and the second-participant parts of R1/R3/F1 are inapplicable. Technical criteria and the obligation to explain all features still apply.
- The topic and use of AI during development were approved. For the defence prepare to change or debug the code independently and offline.
- Newman PNGs were generated from recorded responses. If the instructor requires the Postman Desktop interface, capture the two API results there.
- Obtain a permanent HTTPS CRUD origin, the official fourteen checklist items, physical Android/mobile-data evidence and actual GitHub publication.
