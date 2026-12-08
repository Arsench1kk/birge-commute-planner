# Team

## Owners

Arsench1kk and Ulykbek228 plan to submit as a pair. The table is a proposed split for upcoming work and the defence, pending agreement between the two members. The existing baseline commits are attributed to Arsench1kk.

| Area | Proposed owner | Proposed reviewer |
| --- | --- | --- |
| Locations, `lib/features/locations/` and `test/features/locations/` | Arsench1kk | Ulykbek228 |
| Commutes, `lib/features/commutes/` and `test/features/commutes/` | Ulykbek228 | Arsench1kk |
| Account, `lib/features/account/` and `test/features/account/` | Ulykbek228 | Arsench1kk |
| HTTP and errors, `lib/core/api/` and `test/core/api/` | Arsench1kk | Ulykbek228 |
| Durable storage, `lib/core/storage/` and `test/core/storage/` | Ulykbek228 | Arsench1kk |
| Shared UI and navigation, `lib/core/ui/` and `test/core/ui/` | Arsench1kk | Ulykbek228 |
| App entry point and environment, `lib/main.dart`, `lib/core/env.dart` and `env/` | Arsench1kk | Ulykbek228 |
| Mock CRUD service and Postman collection | Ulykbek228 | Arsench1kk |
| Signing, verification and GitHub Releases | Arsench1kk | Ulykbek228 |

## Workflow

Use one GitHub repository and `feature/<name>` branches. The reviewer leaves at least one comment per PR that changed something, approves after checking the changes and merges to `main`. Keep genuine commit authorship visible in the merge history. On defence day, each person demonstrates their feature, works independently offline and explains a decision in the other member's area.

The [shared GitHub repository](https://github.com/Arsench1kk/birge-commute-planner) is public. GitHub sent Ulykbek228 a collaborator invitation with write access. Ulykbek228 needs to accept it before working in the shared repository.

The two baseline commits predate the switch to a pair. Confirm with the instructor how they count toward R2 and obtain approval for the change of format.

## Contributions

R3 requires each member to account for at least 35% of the commits. Use your own name and email and write messages that describe substantive changes. Paste the actual `git shortlog -sn HEAD` output here on defence day. The baseline currently has two commits under Arsench1kk. Ulykbek228 has joined the planned team and their contributions will be recorded as they land.

## Decisions

- Photon provides bounded Almaty search at `https://photon.komoot.io/api/`. — Arsench1kk
- JSON Server serves local CRUD at `http://127.0.0.1:3010/commute-plans`. Android debug uses `http://10.0.2.2:3010`. The release can use a configured HTTPS CRUD origin. — Arsench1kk
- Resolve the two places by OSM type and ID using their original search queries. — Arsench1kk
- Store the demo token in secure storage, settings in preferences and durable files in Documents. — Arsench1kk
- Inject deterministic fakes for the defence. — Arsench1kk
