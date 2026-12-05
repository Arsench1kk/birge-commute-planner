# Architecture decisions

1. Use Photon with an Almaty bounding box and debounced query. The live contract was verified before integrating; Overpass instances returned errors during the evaluation. Owner: Arsench1kk.
2. Keep trip CRUD on JSON Server locally with a configurable HTTPS origin for distribution. Reusing Vapor would leave edit and delete outside its current commute-intent contract. Owner: Arsench1kk.
3. Keep the passenger product to personal planning, with locations and weekly schedules. Driver dispatch and operational reservations belong to the commercial service. Owner: Arsench1kk.
4. Require a token through the account gate and use an explicitly labelled demo login. Real SMS and account infrastructure would add dependencies to the offline defence path. Owner: Arsench1kk.
5. Use Provider with a notifier for each feature and constructor-injected repositories. A global UI state object would couple catalogue, account and CRUD lifecycles. Owner: Arsench1kk.
6. Select live or deterministic fake repositories at the composition root. Conditional network calls scattered across screens would make defence mode hard to verify. Owner: Arsench1kk.
7. Instantiate one ApiClient type for both origins with explicit bearer scope. A shared global authorization header could leak the private token to Photon. Owner: Arsench1kk.
8. Combine plan data and OSM results by element type plus ID in a model. Matching by display name would be ambiguous and hard to test. Owner: Arsench1kk.
9. Store dates and arrival times as local service dates and wall-clock times. Treating them as instants would change the intended arrival time when the device timezone changes. Owner: Arsench1kk.
10. Keep session, preferences and durable files in separate device storage mechanisms. Moving all values into SharedPreferences would expose the token and embed photo data in preferences. Owner: Arsench1kk.
11. Cache a successful catalogue response in Documents and display it on no connection. Hiding 503 or malformed payload failures behind the cache would obscure distinct recovery paths. Owner: Arsench1kk.
