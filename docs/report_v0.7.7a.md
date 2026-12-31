
## Movement by direction in v0.7.7a

Press K to open or close Movement. Use Up and Down to change between session and lifetime totals, model totals and individual weapons. Left and Right select a weapon. Scroll for sprint starts, crawl strokes and airborne movement. J opens Combat. Session starts at game launch. Time spent in the menus is excluded.

Each physics tick compares the actual ground-plane position before and after collision resolution. The direction is relative to the player's heading, using eight equal 45-degree sectors. Vertical motion is excluded from distance. The game rejects idle correction, tiny jitter and oversized movement. Turning alone contributes nothing. Sliding against a wall earns only actual displacement.

The eight direction rows are mutually exclusive. In the summary, backward includes both backward diagonals. Side only includes pure left and right. All diagonals includes forward and backward diagonals. Summary groups overlap, so use the individual rows when summing.

| Measure | Rule |
|---|---|
| Steps | Estimate one per 0.75 m of combined grounded walking, sprinting and crouching. Credit the step to the direction and mode where it finishes. |
| Crawl strokes | Estimate one per 0.75 m of crawling, using the independent crawl animation rhythm. These never add to steps. |
| Air | Track horizontal distance in its own mode. Airtime includes straight-up jumps. Directional air seconds only include time with horizontal travel. |
| Starts | Count a new stretch when movement begins again or changes direction. Mode starts also count a change between walking, sprinting, crouching, crawling or air. Saving mid-stride does not start another stretch. |
| Time | Record in-game movement time in seconds. Holding a blocked direction earns no moving time. |
| Earlier history | Preserve saved totals. Steps and metres without directional data remain unclassified. Only the first profile launch imports prior progress. |

The movement.csv export contains a row for each direction and mode with metres, moving seconds, steps, crawl strokes and starts. Filter period and scope before adding values. Session and lifetime are separate views of the same underlying events. The model and instance scopes use the active weapon. Time when empty-handed appears only in total. Empty mode rows for individual weapons are omitted. The full JSON also keeps stationary airtime and historical totals.

These are in-game estimates. They cannot certify physical exercise or secure a public competition. A multiplayer version should compute movement from server-confirmed positions, classify transports and forced motion separately and keep a versioned leaderboard ruleset. Candidates include backward sprint distance, most crouched steps, longest crawl and airtime. Avoid awarding button presses or counting the same diagonal as two steps.

Orbit adds orbit_stats.json and orbit_movement.csv with the same scopes as the main reports. These are subsets of the overall records. Do not add them to the overall counts. Movement batches flush when toggling. A stride belongs to the view where it finishes. Actions use the view at commit, including reload completion.

## 0.7.7a · Comparing views

Open J for combat or K for movement. Both start with the active camera mode. Press B inside either screen to cycle A normal, B orbit and All combined. The filter does not change the camera. The selected weapon and scope stay in place. Up and Down change scope. Left and Right change weapon. X switches first and third person within normal gameplay.

All counts each camera-tagged event once. Ratios use the combined numerator and denominator. The longest hit takes the maximum. Mode history begins with v0.7.7. Untagged older events stay in the profile, Tab lifetime totals and legacy_stats.json. They cannot be assigned to a camera reliably.

The ZIP pairs normal_stats.json with normal_movement.csv for A, orbit_stats.json with orbit_movement.csv for B, and stats.json with movement.csv for All. The summary includes a session comparison.

Quick test in an open lane. Walk in A, jump once and shoot twice. Toggle B and backpedal, jump twice and shoot three times. J should show 2, 3 and 5 shots. K should show 1, 2 and 3 jumps in a fresh session. Verify that changing filters leaves the camera unchanged.
