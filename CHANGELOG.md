# Changelog

## 1.2.0

- Plan a return trip from a saved trip's details, with reversed endpoints and a separate arrival time.
- Open directions in OpenStreetMap from the two resolved endpoints.
- Identify the offline catalogue in the search screen and include more Almaty streets. Show house numbers returned by Photon and allow up to 12 live results.
- Provide a live-catalogue preview with in-memory trips alongside the offline defence build.

## 1.1.0

- Improved compact and wide catalogue and commute layouts.
- Refined the edit flow and verified authentication, retry, join and confirmed deletion in offline Flutter tests.
- Preserved recent catalogue queries across a cold offline restart and handled a session ending during a private request.
- Clear the place validation message as soon as a new point is selected.
- Return to the list from the missing-commute screen.

## 1.0.0

- Added the signed-in catalogue, weekly schedule, trip CRUD and profile flow.
- Connected Photon search and local JSON Server, with deterministic defence repositories.
- Added durable preferences, demo session and catalogue cache.
- Verified transport, account, recurrence and widget behaviour with offline tests.
