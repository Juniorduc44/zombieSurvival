# Range 01 · Progression design v0.7.3

## Live on the range

Shots currently have two independent results. Damage measures weapon output in the simulation. The XP preview estimates how the same contact might reward a future character. Changing XP does not change the target, its damage or the trajectory. The range cannot award spendable XP, kills or assists.

The adjustable baseline in config/progression.json is 10 XP per landed firearm shot. Divide percent values by 100 when applying them. Use unrounded distance from the shooter to the hit. Keep full precision in history and round the displayed result to two decimals.

- Body hit earns 10 × (1 + 0.001 × metres).
- Head hit earns 10 × (1 + 0.010 × metres). Only the distance component receives the tenfold multiplier.
- A miss, dry trigger, knife swing or area effect earns zero in this preview.
- The UI can display the same two-decimal number for slightly different hits. The saved session total uses unrounded numbers.
- The preview starts with the first eligible shot in this revision. Existing totals and historical outcomes survive unchanged.

| Distance | Body XP | Head XP |
|---|---:|---:|
| 0 m | 10.00 | 10.00 |
| 10 m | 10.10 | 11.00 |
| 25 m | 10.25 | 12.50 |
| 50 m | 10.50 | 15.00 |
| 100 m | 11.00 | 20.00 |

The longer examples are for balance testing. The current range has a far mannequin at about 24 m.

## Prototype rules tested in isolation

The range never calls the settlement code. Tests in tests/controls.gd exercise the following provisional values from config/progression.json.

Give each enemy life its own contribution record. Record unique, positive damage events. At death grant one kill payment of 50 XP to the final contributor and one 20 XP assist to each other qualifying contributor. Keep hit XP earned by all shooters. Repeated damage by one player never creates multiple assists. Replaying the same death returns no second payout. An eventual server should establish the lethal event, maintain the record and settle it once.

For example, someone lands two body hits at 25 m before a teammate finishes with a 10 m headshot. The first player receives 20.50 hit XP plus 20 assist XP. The teammate receives 11 hit XP plus 50 kill XP. Total awards are 40.50 and 61.00.

A proposed distance skill of +20% increases the bonus portion only. A 100 m body hit moves from 11 to 11.20. A 100 m head hit moves from 20 to 22. A separate accuracy test combines a 15% skill reduction and a 25% supported bipod reduction into 40% less simulated spread. The bipod term drops away when support is lost. A provisional 75% ceiling keeps some dispersion. These are test values, with no attachments or skill points enabled in gameplay.

## Decisions for future zombie tests

1. Group all pellets by the trigger event. Use one base hit payment per shot with the highest eligible region bonus once. Keep individual pellet contacts for damage analysis. A slug gives one contact. Compare the resulting XP per minute against the pistol and rifle.
2. Configure game damage by weapon model, ammunition profile, range band and struck region. Resolve helmet absorption and remaining durability before deciding whether a head contact ends a life. Keep the head contact in anatomy statistics even when armor absorbs it. Decide whether fully absorbed hits earn XP before releasing ranked play.
3. Compare a long-range precision branch, a distance XP branch and an equipment-support branch with the same point budget. Track actual spread and reward changes separately in the character sheet. The long-range branch should only contribute past its configured threshold.
4. Before multiplayer, decide an assist time window, handling of enemy healing and environmental deaths, and how to limit farming by repeated low-damage hits. Test these against both high-rate and low-rate weapons.
5. Keep the current animation and audio timing until a replacement model passes the same draw, reload, impact and handling tests. Record the source and redistribution license for each external asset before bundling.
