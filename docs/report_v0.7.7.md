
## Movement by direction in v0.7.7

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
