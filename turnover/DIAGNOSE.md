# Diagnose · v2.0

> Reconstruct the reported action before changing behavior. Give a brief timeline, expected and observed outcomes, confidence and the smallest reproducible test.

- ZIP supplied? Read it privately in place. Start with summary.txt, interactions.json and engine errors. Compare the reported build with CURRENT. Use the matching version's rules.
- Did the action reach the game? Match intent, decision and outcome in session.jsonl by request ID. Check pending, unmatched and dropped counts. Missing telemetry means unknown. A held trigger can produce multiple shots.
- Was it rejected? Check drill phase, cooldown, draw, reload, menu focus, ammo and player death. For completed attacks join effect ID to the committed event. Inspect drills.json for the same life, hit zone, before/after HP, distance, obstruction and final result. A completed lane need not be a kill.
- For movement compare the measured displacement and camera mode. Check A plus B against All using counts. Recompute ratios. Avoid counting blocked movement as steps.
- No ZIP? Use a reproduction or failing test. Record what remains unverified. Keep personal paths, machine names, identifiers, private logs and saves out of Git.

**Exit** — Expected behavior goes to [SAVE](SAVE.md) if it changes the handoff. For an authorized repair go to [CHANGE](CHANGE.md). Otherwise report the proposed repair and acceptance check.
