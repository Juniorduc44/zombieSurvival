# First Contact · Range 01 v0.8.0c

**Fastest test** — Start in the range. Press **L**, then **N**, then **4**. Keep your hands off the controls. The three-second countdown ends, an infected depot worker closes the gap and the first strike should take your health from 100 to 85. You can do this with an empty inventory. The first hit comes about 11 seconds after selecting the drill.

Extract each checkpoint in a separate folder. Use Godot 4.8 Standard and run bash play.sh at the project root or import project.godot and press F5. No Blender, server, account or extra downloads needed. Open one build at a time.

## Your test card

| Try | Action | Expected |
|---|---|---|
| First hit | L, N, 4 and stay still | Right-side health panel flashes the actual region struck. Press J to check damage received. |
| Evade | T to restart. Hold A or D as the arm rises and keep moving to the side. | The swing misses. Leaving reach ends the run after recovery. |
| Cover | N, then Y to show barrier ON, then 4. Stay in place. | One swing meets the transparent panel. No damage. Open N and turn Y off for normal contact. |
| Injury | Take the pistol and spare rounds at the range. L to depot. N, 3, then hit the same leg twice. Try it closer if needed. | The target slows from 2.0 to 1.3 m/s. The reduction applies once. Headshots on a fresh target use a 4× multiplier. |
| Defeat | Start Contact without the barrier. Stay in reach for seven hits. | The last strike credits the remaining 10 HP. One collapse, then safe placement. T starts a fresh life with the ammunition you had left. |
| Moving practice | In N, press M to choose MANNEQUIN. Use 1 for crossing, 2 for cover, 3 for approach or 4 for a harmless close pass. | Blue-green lane markers, unlimited trainer health, no attacks. M in the selector restores INFECTED. |
| Competitive Diversity | Move after taking damage. Switch B on and off during the run. Open J, choose the infected activity with Y and cycle B inside the menu. | A and B preserve their own totals. All combines tagged events once. Rates use the combined counts. K retains directional movement. |
| Evidence | Use F2 in both rooms, P if anything looks wrong, then F8 and F9. | Share the local playtest ZIP for analysis. Attach P screenshots separately. F10 also writes an exit ZIP. |

**L** switches rooms. **E** works at the right-hand shutter, south return panel and ready-bay console. **N** selects a drill from the depot. **T** repeats the last selection. **Backspace** aborts to the bay, including from the Esc pause page. **U** toggles path dots, **O** shows hit volumes and the last confirmed outgoing contact. **X** switches first and third person. **B** toggles orbit in gameplay, right mouse steers. **R** reloads from matching ammo in your pack. **V** switches the rifle. Bring ammunition from the range, where G drops and Z places. Return empty ammo boxes at the range for replacements.

## What this milestone measures

One opponent follows a marked path. Only Contact includes a melee attack. The other three drills isolate moving aim, cover and distance. Starting a route places you at its test mark. Placement and reset earn zero steps. Infected Contact starts you 0.84 m south of the final stop so a real hand sweep can connect. The optional physical barrier crosses this gap. Walking into a route can end the run as obstructed. Perception, general pursuit, crowds, armor, rewards and permanent wounds are future work. Current graphics are jointed prototype geometry. The green guide dots are optional.

**Damage** — Each life has one shared 100 HP pool. The unarmored infected takes base power multiplied by 4 for head, 2 for neck, 1 for torso or abdomen, 0.9 for pelvis and 0.65 for limbs. Grenades have a separate area category. At 25 cumulative effective damage to either leg the speed becomes 65% of normal. Incoming strikes deal 15 before capping at remaining health. Higher and lower swings use the same right-hand region and sweep through the posed body. Windup takes 0.65 s, sweep 0.23 s and recovery 1.5 s. No further scoring after a terminal hit. XP remains a preview.

**Records** — J reports damage dealt and received by region in its session and lifetime views. Weapon views show outgoing activity. Y inside J cycles All, range, mannequin, infected and depot free practice. B inside J or K changes the view filter only. An outgoing action uses the view at firing. An incoming action uses the view at contact. Starts and endings can fall into different view buckets. The combined record counts one event at a time. A completed drill includes either combat outcome or a finished route. A hit on an unlimited mannequin awards practice points. Use the infected filter for health comparisons.

**Privacy and persistence** — This build forks range_080c.bin once from the most recent supported branch available on first launch, including v0.7.7a. The older files remain separate. Later changes in older copies do not merge. Quit mid-drill records an incomplete run. A stored run missing its ending is closed on the next launch in the bay. If interrupted, only committed movement is guaranteed. An F8 or exit report includes local IDs, inventory, performance, event history and potentially engine log paths. Check the ZIP before sharing. There is no upload.

**Developer notes** — The original proposal is preserved in this folder. The live constants and health rules are in core/contact.gd. See game/body.gd for movement-independent query regions, game/drill.gd for lane and life management, game/infected.gd for poses and sweeps, core/recorder.gd for exports. In drills.json each event carries drill, life, source and positional information where applicable. outcome.attack identifies a single swing or use, including effective loss. A final encounter record links the decisive attack. Positions serialize as Godot vector text. performance.csv adds the scene to each sample. The latest two-body probe uses actual collision queries. The calibration room keeps all six fixed trainers.

**Verification** — Run bash play.sh --test. The 542 passing headless checks include repeated regressions, synthetic migration fixtures, 38 region probes, four routes, a blocked shot, a sidestep, barrier contact, fatal and nonfatal damage, reset, recovery and mode accounting. The actual controller reached first contact on physics tick 653 in all three headless fixed-frame runs (30, 60 and 120). Those runs test timing. Measure frame rate on your own display. Check camera clearance, readable UI, audio sync and perceived strike timing in desktop play.
