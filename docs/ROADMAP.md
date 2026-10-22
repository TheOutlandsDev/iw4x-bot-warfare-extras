# Roadmap and feedback

The first priority is to make the existing extensions reproducible, understandable, and testable. More bot options are useful once the current behavior has a clear baseline and evidence behind it.

This is a direction for development, not a release schedule. Items below are proposed work unless they are listed as current behavior. Suggestions and setup reports are welcome through the repository issues.

## Current source release

- Original local extensions for stable bot personalities, bounded learning heuristics, Q3-style behavior, and chat/team-communication hooks.
- A rebuild recipe for the exact fingerprinted local Bot Warfare 2.3.0 baseline, with upstream notices retained.
- A preview-first Python trainer for copied learning captures and two local presets.
- Source-derived commands, offline Python checks, and explicit validation limits.

The source release does not establish GSC compilation, live gameplay, performance, or multiplayer compatibility. The 2025 tutorial is historical context; current local customization evidence comes from 2026 backups.

## Next: establish runtime evidence

1. **Document a reproducible first-run setup.** Record the exact IW4x build, baseline fingerprints, generated artifact, map/mode, and preset. Confirm that the GSC loads before judging behavior changes.
2. **Check one subsystem at a time.** Establish upstream behavior, then observe personalities, learning, style, chat, and team communication with controlled dvar changes. Record failures as well as successful checks.
3. **Measure practical costs.** Compare frame/server behavior, bot counts, event volume, and learning-file writes on the same setup. Avoid calling a preset faster or more realistic without an actual comparison.
4. **Exercise common modes and transitions.** Check respawns, map changes, teams, menu access, chat locks, persistence reload, and an extended match. Multiplayer needs a separate test report.

These steps require a user-run test installation. Offline reconstruction and Python tests remain separate checks.

## Possible tool improvements

- Clearer baseline rejection messages and a compact, private-data-free diagnostic summary.
- Additional reviewed recipes for specifically identified upstream payload sets. Each needs its own source comparison, hashes, attribution review, and reconstruction tests.
- Better capture validation, malformed-row reporting, and clearer handling of overlapping event inputs.
- A documented, validated game-log dialect before recommending the optional aggregate-log path.
- Safer comparison of generated learning files, including readable before/after counters and bias changes.

## Possible gameplay and preset work

- Quieter chat presets and a clearer split between casual replies and tactical team communication.
- Presets for approachable, balanced, and more aggressive lobbies, with exact settings and tested tradeoffs.
- Better explanations of which personality/style/learning switches depend on each other and when changes take effect.
- Map/mode-specific feedback on movement trouble, objective pressure, and bot fill behavior.

These are proposals, not implemented features or promises of compatibility. This project currently uses rules and bounded biases; a future idea involving statistical training or an external model would need its own design, privacy review, and validation.

## What makes a useful suggestion?

Describe the situation, the change you want, and the result you would use to judge it. Include the map/mode or tool stage when relevant. Say whether your priority is easier setup, calmer chat, stronger bots, lower overhead, fewer file writes, or clearer diagnostics.

For compatibility requests, identify the separate dependency/source revision rather than asking for “the latest” in general. For balance requests, give a small example of the current behavior and a proposed preset/dvar change if you have one.

Use [CONTRIBUTING.md](../CONTRIBUTING.md) for report and pull-request guidance. Keep logs, profiles, player identifiers, demos, and learned captures private. Small synthetic examples and redacted observations are enough to begin a discussion.
