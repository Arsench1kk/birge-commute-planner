# Author and ownership

| Area | Owner |
| --- | --- |
| Locations, catalogue models, state, UI, tests | Arsench1kk |
| Commutes, forms, weekly schedule, state, UI, tests | Arsench1kk |
| Account, session, preferences, camera, UI, tests | Arsench1kk |
| Shared API, storage, theme, environment, navigation and tests | Arsench1kk |
| Documentation, signing, verification and release | Arsench1kk |

## Workflow

The instructor approved individual work and defence. Changes are tracked as real commits under the student's configured identity. The student reviews and rehearses the implemented flow. Pair review and partner approval in R2 are inapplicable.

## Contributions

The repository has one human owner. Record actual Git history for the defence. The two-person 35% split in R3 and the two-person ownership clauses in R1/F1 are inapplicable. The ownership and meaningful history requirements apply.

## Decisions

- Photon provides bounded Almaty search at `https://photon.komoot.io/api/`. — Arsench1kk
- JSON Server serves local CRUD at `http://127.0.0.1:3010/commute-plans`. Android debug uses `http://10.0.2.2:3010`. The release can use a configured HTTPS CRUD origin. — Arsench1kk
- Resolve the two places by OSM type and ID using their original search queries. — Arsench1kk
- Store the demo token in secure storage, settings in preferences and durable files in Documents. — Arsench1kk
- Inject deterministic fakes for the defence. — Arsench1kk
