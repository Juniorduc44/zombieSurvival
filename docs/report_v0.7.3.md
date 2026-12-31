# Range 01 · Playtest report v0.7.3

By default Pop!_OS stores the files in ~/.local/share/range01. A custom XDG_DATA_HOME replaces ~/.local/share. Close the game before copying or backing up profiles. The report is for review. It cannot restore a character. Back up the range_073.bin file and its .initialized marker together.

## What to send

Use the newest Range01_v0.7.3_*_exit.zip. The eight-character session code also identifies any separate PNGs. Review the archive before sharing. The trace includes in-game positions, view changes, actions, local identifiers and times. The engine log may include local paths and hardware details. The export removes per-item seed_hex and excludes screenshots. No data is uploaded automatically.

| File | Contents |
|---|---|
| summary.txt | Version, engine, audit, session counters and peak engine allocation |
| stats.json | Session and lifetime totals plus models and instances keyed by ID |
| profile.json | Item records, locations, inventory history and accepted events |
| session.jsonl | One local trace record per line, including unsuccessful input and reasons |
| system.json | Engine version, OS, display driver and graphics adapter when exposed |
| performance.csv | Approximately one-second samples and a final partial interval at exit |
| previous_unclosed.jsonl and .csv | Included after detecting an interrupted run of this revision |
| engine.log | Godot output if available |

## Reading the numbers

- Firearm accuracy divides successful shots by rounds fired. A missed round counts as wasted. Dry clicks, grenades and knife swings stay outside firearm accuracy. One blast can make several area contacts. A shotgun trigger scores one ray. Hits count successful uses. Targets count contacts.
- Direct body hits include melee. Longest and mean distances exclude area effects and old unclassified hits. A missing denominator yields a dash in the UI and null in JSON. Legs cover thighs and lower legs. Feet are counted separately.
- Reloaded rounds count transfers from reserve. T resupplies are separate. A switch assigns credit to the incoming weapon when a previous item was equipped. Usage share is the item's accepted uses divided by all uses. Rates use equipped time and can include pre-upgrade uses with no historical time. Treat lifetime rates on older saves as estimates.
- Inventory events follow the item involved. Travel and equipped seconds follow the active weapon. Unequipped movement is included in totals. Time counts gameplay ticks with an equipped item, including readying and reloading. Menus pause this clock. Travel accumulates actual horizontal movement after collision. Step counts retain the original 0.75 m estimate across all travel including horizontal travel in the air. Legacy travel stays unclassified.
- Performance samples describe this run, including menus. FPS and frame times use Godot process deltas, not an external GPU profiler. Memory is Godot static allocation in MiB. Unavailable video memory counters can return zero. A headless test gives no prediction of real GPU speed.

## Recovery and limitations

Accepted item and combat actions update the checksummed snapshot immediately. Movement and equipped time flush about every two seconds, at item transitions, in menus and at exit. An interruption can lose an incomplete interval or a pending reload. The next launch checks a local marker, retains the last flushed trace and adds it to the new report. A marker can also indicate an export failure. This mechanism cannot recover unsaved frames or diagnose every engine failure.

Each build forks once. Moving backward and playing an earlier build does not synchronize changes into a newer one. Save and report size grow with the event history. On long stress tests watch F2 for spikes during firing. Reports and traces stay on disk until you remove them. Keep save files separate from reports.

## Changes in 0.7.3

The current revision stores crawling metres, prone entries and an XP preview. Search stats.json for crawling, prone_entries, scored_hits, preview_base, preview_distance and preview_total. Each new direct firearm hit preserves the rule revision, base, bonus percentage, bonus amount and total under outcome.xp_preview in profile.json. Earlier hits still count toward damage and accuracy. The preview starts at zero on upgrade. No character ranks change.
