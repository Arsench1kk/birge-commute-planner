# BIRGE Commute Planner — Final Project Proposal

**Status.** The instructor approved the topic. Arsench1kk now plans to submit with Ulykbek228. Instructor approval of the updated submission format is pending. AI is permitted during development.

**User and purpose.** A student who commutes across Almaty can find departure and destination points and save a weekly travel plan with their usual arrival time.

**Features.** Locations provides place search and details. Commutes owns CRUD, weekly scheduling and the join to both places. Account owns login, session, settings and photo.

| Screen | What it shows |
| --- | --- |
| Login | Demo sign-in with validation, progress and errors. The signed-in entry is the catalogue. |
| Home / Weekly Schedule | Upcoming plans by weekday, with an empty-state action. |
| Place catalogue | Places in the study area, debounced server-side search, four list states and a stale-cache banner. |
| Place detail | Name, coordinates, OpenStreetMap link and an action to select the place for a commute. |
| My Commutes | Loading, error with Retry, empty with an action, or saved plans. Removal requires confirmation. |
| Commute detail | Schedule and both places from the catalogue. |
| Commute form | Create or edit two places, date, weekdays, arrival time, trip type and walking limit. Prompts before discarding changes. |
| Profile and settings | Dark mode, default catalogue filter, camera photo and sign-out. |
| About | Version, build mode, environment, API host and licences. |

**Data.** Photon provides GeoJSON for `Place(osmType, osmId, name?, city?, geometry)`. The nested geometry holds longitude and latitude. JSON Server stores `CommutePlan(id, originPlaceKey, destinationPlaceKey, originSearch, destinationSearch, startDate, weekdays, arrivalTime, maxWalkMinutes, tripType, note?)`. A Dart model will join the plan to both places by OSM type and ID, with a unit test for the join. See [TEAM.md](TEAM.md) for the endpoint addresses.

**Storage and device.** Secure storage holds the demo token. Preferences hold theme, catalogue filter and photo filename. Documents holds the last catalogue response and profile photo. Camera permission is requested when the user taps the photo action.

**Ownership and demo.** Under the proposed split, Arsench1kk demonstrates location search and place selection. Ulykbek228 demonstrates plan CRUD, the weekly view and session recovery. Each participant prepares their own feature and one decision from the other participant's work. See [TEAM.md](TEAM.md).

**Risks.** The public catalogue can be sparse or unavailable, so the app handles missing names and caches the last results. Deterministic fakes cover the exam demo. The release requires a reachable HTTPS CRUD host for the mobile-data check.
