# First Contact | Range 01 | v0.8.0
Milestone 1.04 • Proposed 31 December 2026 • Based on v0.7.7a • Awaiting build approval

## The first minute

Collect equipment at the existing range. Use E at a new shutter control to enter a municipal ambulance depot. An amber lamp lights up over Bay 03. A figure walks across the apron, disappears behind a parked ambulance and emerges through the service gate. An injured leg slows it. In the contact drill, a raised arm signals an incoming strike. Sidestep to evade it or take the hit and see the affected region highlighted on your own body diagram. End the drill and try again from a different perspective.

The release question is whether one moving opponent and one player can exchange accurately located hits through changing poses, distance and cover. Start with a jointed mannequin. Substitute an original infected appearance and walk cycle only after verifying the same controller and hit regions.

## Separate test space

Keep the existing roughly 14 × 39 m range and its six fixed trainers as the default calibration room. Load the depot separately. Retain a single player, inventory, camera controller and recorder. Start with flat concrete, painted numbers, lane stripes and simple solid geometry. Fixed lighting makes tests repeatable.

Proposed coordinates in metres, origin southwest, east X, north N. Use Godot (X, height, −N). The 48 × 60 m yard has 3 m perimeter walls. Leave at least 2 m clear on scripted routes.

| Space | X / N bounds | Purpose |
|---|---|---|
| Ready bay | 16–32 / 0–8 | Spawn at (24,5), console (21,5), exit north through X 21–27. No active threat until started. |
| Open apron | 8–40 / 8–24 | Crossing drill, free movement and orbit checks. Paint firing marks at (24,10) and (18,10). |
| West loading block | 8–16 / 26–44 | Full cover and an 8 m bypass along the west wall. |
| Ambulance | 21–27 / 28–31 | Solid 2.8 m high proxy for line-of-sight checks. No glass or underbody gaps yet. |
| Service garage | 32–44 / 26–44 | U-shaped walls, open south with a west gate at N 34–37. Test camera collision. |
| Rear lane | 4–44 / 46–58 | Bay 03. Keep X 18 clear for a 45 m approach. Mark 5 m intervals. |

## Four repeatable drills

Select at the console. Give a three-second countdown, optional path guides and a pause-menu abort. Only one opponent exists at once. Stop and log an obstruction instead of teleporting through it.

| Drill | Route (X,N) | Acceptance |
|---|---|---|
| Crossing | (8,18) ↔ (40,18), 1.5 m/s | Track moving hands and feet in both directions. |
| Occlusion | (17,35) to (38,35), 1.5 m/s | From (24,10), the ambulance interrupts sight before the gate. Shots into solid cover cannot hit the target. |
| Approach | (18,55) to (18,12), 2 m/s | From (18,10), verify range reporting, leg slowdown and lethal hits. |
| Contact | (24,22) toward (24,12), 1.4 m/s | Stop at reach. Wind up for 0.65 s, sweep once and recover for 1.5 s. Stepping away or behind cover prevents damage. |

The contact drill follows a marked lane. Leaving reach is a successful evasion. Free pursuit and general navigation come in v0.8.1.

## Shared 19-region anatomy

Use five central keys for head, neck, upper torso, abdomen and pelvis. Use left and right shoulder, upper arm, forearm, hand, thigh, lower leg and foot. Sides always belong to the body owner. Share region names and logic while fitting shapes to each character.

- Retain a movement capsule for world collisions. Attach separate query-only damage volumes to animated joints. The capsule must never absorb a hit intended for a body part. Keep the world body active when hidden in first person. Cosmetic first-person arms never receive damage.
- Proposed collision bit values are 1 world, 2 stationary targets, 4 player movement, 8 enemy movement, 16 player regions and 32 enemy regions. Update query masks and exclude the attacker. Synchronize pose and volumes before resolving contact each physics tick.
- Test standing, walking, sprinting, crouching, prone, jumping, turning and weapon handling. Probe hands and feet at stride extremes. The old standing head location must become empty in prone. Show translucent region outlines and last contact point in developer mode.
- A shot uses the nearest unobstructed region. Sweep the attacking hand between successive poses. Check intervening walls and allow one damaging contact per attack and victim. Never randomly assign a hit region. Keep grenade area damage separate. Orbit camera location must not change the attack origin.
- Use synthetic probes to exercise all 38 region identities across both bodies. Exclude diagnostics from saves, XP and competitive statistics. A normal attack need not reach every region.

## Proposed tuning for the first build

Give each life 100 HP. Track effective damage by region and one shared remaining health pool. Keep the range weapon values. Unarmored infected multipliers are head ×4, neck ×2, torso and abdomen ×1, pelvis ×0.9, limbs ×0.65. At 25 effective damage to either leg reduce speed by 35% once. A fresh unarmored infected can fall to one 25-point pistol headshot. Fixed mannequins keep their calibration scores.

Use a separate player table starting at ×1 and a 15-point enemy strike. Flash the affected region on a small silhouette with HP remaining. Store raw, mitigated and effective damage. Cap effective loss at remaining HP. No player movement penalties yet.

At zero HP stop attacks and scoring immediately. Record one defeat with the final source. Play one collapse, then offer reset. On player defeat return safely to the bay. Reset assigns a fresh life ID, restores drill health and preserves ammo spent. No permanent death. Keep XP in preview. Defer helmets, ammunition penetration, skill modifiers and actual rewards.

## Save and Competitive Diversity rules

- Fork the newest supported profile once into range_080.bin, including direct upgrades from 077a and 077. Preserve all old files, item IDs, loaded magazines and box quantities. Flush movement before transfer. Exclude spawn, reset, scene placement and forced displacement from voluntary travel.
- Use a separate depot location ID. Until dropped items have scene ownership, restrict depot drops with a clear prompt. Leave existing floor items at the range. On interruption resume in the safe bay and mark the drill incomplete.
- Extend the fixed six-target registry to include active actors. Store event, session, scene, drill, life and attack IDs, source, victim, region, position, distance, stance, mode, weapon model and instance, damage components, HP before and after, result and timestamp. Reject duplicates and post-death hits.
- J separates damage dealt and received. K retains movement. Show attempts, hits, misses, blocked attacks, defeats, deaths and completed drills. Separate fixed practice from moving drills and later survival. Track body regions independently for attacker and victim.
- A covers normal first and third person. B covers orbit. All counts each tagged event once. Recompute accuracy from totals. For outgoing attacks use mode at launch, for incoming hits use mode at contact. Preserve legacy records separately. Training stays off future public survival boards.
- F8 and normal exit reports include encounters, settings, route, outcomes, performance and anatomy audit. Keep one uninterrupted session across rooms.

## Build and approval gates

1. **Depot walkthrough.** Five round trips without duplicated players, items, recorders, false steps or lost ammo. Check orbit clearance at the garage and ambulance.
2. **Moving dummy and player rig.** Pass all 38 identity probes and pose checks. Run four routes at 30, 60 and 120 rendered FPS with fixed physics. Check obstruction, movement speed and hit alignment.
3. **First infected.** Swap appearance and recheck joints. Verify one blocked attack, one dodge, one incoming hit, leg slowdown, one lethal event and a safe reset.
4. **Release.** Reconcile A and B, test save migration and previous regressions, compare frame time with the range on the same GPU. Deliver a versioned project, test report and desktop checklist. Physical playtesting covers visual alignment, injury readability and camera clipping.

All values are provisional. No new assets, subscriptions or external services are needed for greyboxing. v0.8.1 adds perception and pursuit. v0.8.2 expands injuries and survival. v0.8.3 adds rewards and loot. v0.8.4 tests groups. The automatic shotgun remains a separate planned weapon.
