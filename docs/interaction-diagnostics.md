# Interaction diagnostics · v1.0

Adopted for development after v0.8.0c. This is a release requirement for new and changed interactions. Existing builds have incomplete coverage. Start with the knife and drill termination, then audit every action family below.

## Follow one request from input to outcome

1. **Intent.** At the earliest game input boundary, before any gameplay guard or early return, assign a session-unique request ID. Record action, press or release, monotonic time, physics tick, context, and current state. Record the original request even when a menu or finished drill will block it. Distinguish a genuine second press from key echo, duplicate delivery and a held input.
2. **Execution.** Use the same ID to record accepted, queued or rejected. Include a stable reason and the relevant state, such as remaining cooldown in ms, available ammunition, target distance, controlling menu or drill phase. Record actual execution time separately from queue time. For held fire or continuous movement, link generated actions or measured segments to the original hold. Never invent additional player presses.
3. **Outcome.** Resolve each request exactly once as completed, rejected, cancelled, failed or interrupted. A completed attack can hit, miss or meet cover. Include the actual effect, affected entity and region when applicable, before/after values and linked committed event IDs. Multiple pellets or effects can share one attack. A rejected press has no executed attack. Preserve the reason for a drill ending and which object stopped it.

Log menu changes, focus loss, mode changes, drill transitions and resets in sequence. Resolve or explicitly cancel pending work on transitions. At export mark pending requests as pending. On recovery identify unmatched requests as incomplete. Never infer that no input occurred from a missing record.

## Apply across the game

| Family | Include successful and unsuccessful paths |
|---|---|
| Combat | Fire, slash, aim, reload, swap, mode changes, damage and death |
| World | E interaction, collecting, resupply, placement, dropping, doors and travel |
| Inventory | Selection, inspection, equipment, transfer, consumption and crafting |
| Movement | Walk, sprint, turn, jump, crouch, crawl, blocked movement and airborne transitions |
| Interface | Camera, orbit, menus, drill selection, pause, reset, save, export and exit |

Separate player, AI, automatic and test sources. Tag scene, session, drill, life, A/B mode and relevant local item or actor IDs. Measure intervals from monotonic timestamps. A render frame is never an attempt. Record continuous controls as state changes and bounded summaries.

## Competitive Diversity and privacy

Keep attempted, executed and successful counts separate. Attempts and diagnostic probes never award XP, pickups, distance, damage or kills. Only committed outcomes feed competitive totals. Deduplicate by request and effect ID. Preserve the existing A/B attribution rules.

Trace mapped game actions only. Exclude typed text, chat, unrelated keystrokes, credentials, usernames and absolute machine paths. Keep traces local, bound buffering and retention, and expose dropped-event counts and write failures. Include schema version, build, trace, unresolved IDs and reconciliation totals in F8 and exit exports. Keep raw player reports out of Git and release assets.

## Release checks

- Reproduce the v0.8.0c knife case using synthetic input. Land a hit at about 1 m, press again 136 ms later during recovery, then issue three distinct presses after deliberately ending the drill. Expect five intents, one execution, one damage event and four explicit rejections under the original cooldown rules. Check cooldown and inactive-drill reasons separately. No duplicate credit.
- Separately test physical interception with the drill active. Log the collider and resulting state. Once player contact is playable, verify the next valid strike executes after recovery. Do not conflate an intentional drill end with collision.
- For each changed action test success, rejection, rapid repeat, interruption and retry. Include held input, menu focus, empty inventory, blocked paths and pose changes where applicable. Verify A, B and combined totals.
- Reconcile unique intents against terminal requests plus pending requests. Flag missing, duplicate, orphaned, out-of-order and overdue records. Repeat under 30, 60 and 120 Hz frame schedules with fixed physics.
- Test export during action, normal exit, crash recovery and unavailable storage. Confirm a visible diagnostic warning on data loss. Verify no personal paths appear in shared fixtures.
- Record coverage and known gaps in the release notes. A visible HUD or passing happy path alone cannot verify instrumentation.
