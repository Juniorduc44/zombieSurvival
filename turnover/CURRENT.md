# Zombie Survival · Turnover 001

## Resume point · January 1, 2027

**Next assignment — a new game for [Asmongold’s AI Game Jam](https://joinaigamejam.com/).** The operator wants to start over in a new project and rebuild the mechanics. Alder House is paused. Leave the existing branches, releases, saves and private logs intact. No jam project was created or submitted during this handoff. No active writer or running jobs.

**First action on resume** — Recheck the [official rules](https://joinaigamejam.com/#/rules), dates and portal status. Locate the operator’s new project and read its instructions. If the destination is unclear, confirm it before writing. Start with an original player objective, setting and ending. Establish a dated baseline in the new project before implementing gameplay. Keep a record of design decisions, commits, captures, AI tools, asset permissions and credits from day one.

**Suggested first playable test** — In a new test space, give the player one objective, one infected and cover. Verify that a thrown distraction pulls the infected away, a shot alerts it at the firing position, cover changes pursuit, and the player can win, lose and restart. Check that repeated inputs cannot duplicate damage or rewards. This is a proposed test, not a locked game design.

## Jam constraints to verify again before entry

- The [schedule](https://joinaigamejam.com/#/schedule) starts development January 1 at 06:00 UTC. Entries close **January 28, 2027 at 11:59 PM Central** (January 29 at 05:59 UTC). February 1 is the final. The portal showed submissions and final terms pending at this checkpoint.
- Earlier prototypes, reskins and remasters are ineligible. Build a genuinely new game. Use the old behavior as a reference. Leave old scenes and levels behind. Disclose substantial reuse, credit permitted third-party work and declare AI tools. Ask organizers about ambiguous reuse in #submission-support without posting files or project links.
- Plan at least 30 minutes of gameplay with a clear start and finish. Provide a cover and a YouTube or Vimeo trailer of at least 60 seconds, including at least 30 seconds of uninterrupted, unedited gameplay. Community voting uses trailers.
- Choose a free public itch.io or Spawn release. For itch.io, test a standalone Windows or browser export early. One ZIP must fit 512 MiB compressed and 2 GiB extracted. Spawn hosts browser games. The old Linux source ZIP is unsuitable.
- Check age and account eligibility, including the Discord account cutoff before December 1, 2026 at midnight Central and creator Twitch linking. The operator handles account consent and submission. No platform or team has been selected here.

## Mechanics to rebuild by behavior

- Prioritize movement, crouch, prone, camera clearance and a responsive semi-automatic pistol. Test sight alignment, recoil, one shot per press, empty slide lock, interruptible reload and repeat resupply.
- Use prior detection distances as starting points. Standing 18 m, crouching 13 m, exposed crawling 10.4 m, stationary shaded prone 8 m. Once spotted, posture alone cannot break contact. Track any visible body region. Lose contact only beyond range with full cover. Retain the last seen point and require range for reacquisition.
- Investigate sound at the event location. A visible shadow within standing range can prompt investigation. Test pursuit, dodging, damage, death and retry before scaling to 20 infected. Revisit grenade blast location, cover and limb effects later.
- Record input intent, decision and actual outcome separately from competitive credit. Include rejected, interrupted and retry cases. Preserve durable progress without rewriting full history on every shot.

## Preserved checkpoint

The last playable experimental release is [Alder House v0.8.1i](https://github.com/Juniorduc44/zombieSurvival/releases/tag/v0.8.1i) at `9362299`, manifest `227658d`, experimental head `bc58f7a`. The verified ZIP passed 1,058 checks in 46 runs. The mainline Hunt retest and save optimization remain parked. [Earlier turnover details](https://github.com/Juniorduc44/zombieSurvival/blob/565f307175570c0132557a9e5caa8e78fd7da/turnover/CURRENT.md) preserve the test sequence.

Two [RTX desktop reports](https://github.com/Juniorduc44/zombieSurvival/blob/experimental/lab/STATUS.md) showed about 221 median FPS with occasional long frames. The full-history serialization and checksum probe took 30.29 ms at 3,016 events. Measure frame spikes and input latency early in the new game.

Keep the local probes and TURNOVER-REPORT.md untracked. The restricted rifle and inspected Batmobile stay outside the jam project. No Fab Forest Strip download was found. No release or branch merge is pending.

[Return to START](START.md)
