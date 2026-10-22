# Questions and setup notes

## What is included?

Original local personality, map-learning, Q3-style behavior, and chat/team-communication additions; a fingerprinted rebuild recipe; an independent Python learning-file trainer; and two config presets. The review fragments contain wholly added functions. The patcher integrates those additions and their hooks into a separately supplied Bot Warfare baseline.

The repository does not include the full upstream mod, waypoints, an IW4x installation, MW2 files, demos, logs, or learned player data.

## Is this the exact mod shown in the 2025 video?

No exact revision match is claimed. The owner supplied a historical installation video published July 27, 2025. The preserved local customization backups are dated June 2, 2026. These instructions describe that later local customization and the current source-release tools. The video can provide background, but it is not proof that a current command or extension was present in the filmed setup.

## Which Bot Warfare version does the patcher accept?

It accepts the payload set recorded in `extensions/extension-delta.json`, identified locally as the original Bot Warfare 2.3.0 baseline. All 14 expected payload names, sizes, and SHA-256 hashes must match. The recipe also records the hashes of the three reconstructed scripts.

An IWD with the same version label can contain different files. A current upstream download, a repacked mod, or another customization may therefore be rejected. Read [README.md](../README.md) for the separately acquired upstream dependency and exact verification command.

## The patcher rejected my IWD. Should I change the hashes?

Keep the checks intact. They prevent offset edits from being applied to the wrong source. First confirm that you selected a clean baseline IWD rather than a previously generated/customized one. If the payloads still differ, open a bug/setup report with the source/version, repository revision, command, rejected payload name, and redacted error text. A new baseline requires a reviewed recipe and new validation.

Do not attach the complete IWD or full upstream source to an issue.

## Does verification install or run the mod?

With no `--output-iwd`, the patcher verifies and reconstructs the payloads in memory. It writes no files and starts no game. Adding `--output-iwd` creates a separate IWD at your selected new path. It refuses an existing output and an in-place replacement of the input.

Installation remains manual. Back up your mod folder and close the game before installing your own generated IWD. The build process does not prove game compatibility.

## Can I drop the two extension fragments into my mod folder?

The fragments are for source review. They are not a standalone installation and do not contain the upstream implementation or all integration edits. Use the patcher with the exact accepted baseline. The recipe handles hooks and defaults as well as the added functions.

## Is everything MIT licensed?

MIT covers this repository's original additions, independent tools, presets, and documentation. Bot Warfare retains its upstream custom permission/credit terms and INeedGames / ineedbots authorship. IW4x, Call of Duty, and waypoints have their own terms.

A generated IWD combines upstream scripts with the original additions. The patcher includes an upstream notice and the repository MIT license in that output. Keep both notices and the original author credits, and do not describe the combined archive as wholly MIT. See [UPSTREAM_NOTICE.md](../UPSTREAM_NOTICE.md).

## What has actually been tested?

Release preparation checked source reconstruction and the offline Python tools. The Python tests use synthetic input. No game was launched, and the GSC was not compiled or gameplay-tested during this preparation.

AI behavior, chat pacing, menu access, real log compatibility, performance, and multiplayer behavior still need runtime evidence. [VALIDATION.md](../VALIDATION.md) records the checks and their limits. A successful hash check means the recipe reproduced its expected source; it does not establish that the script runs correctly.

## Does “learning” mean machine learning or a cloud AI service?

The implementation uses counters and rules that adjust bounded behavior biases. The trainer produces version-1 learning files with five counters, six biases clamped to -25..25, and a three-coordinate mean death position. It does not train a neural network or call a cloud service.

The in-game extensions react to events such as kills, deaths, damage, movement trouble, and objective interactions. The Python trainer rebuilds a learning file from copied capture data. These paths use related data, but offline training is not a live controller and does not guarantee better gameplay.

## Why did repeated training change my counters?

By default the trainer rebuilds from the selected events, so the same input gives the same result. `--add-existing` intentionally adds the existing counters and biases. Running it again on overlapping events can count those events again.

The coordinate fields describe the mean death point in the current event capture when it contains deaths; otherwise the prior coordinates are retained. They are not a weighted historical mean of all accumulated death counters. Version 1 does not store a separate coordinate sample count.

`--use-game-log` can also overlap the extension event capture. Its legacy combat-field interpretation has not been validated against a live IW4x log dialect. Leave that option off until you verify your log format, and use one selected map when enabling it.

## Where should I run the trainer?

Use a copy of your capture directory. Preview is the default. Writing requires both `--write` and a new `--output-dir` outside the entire copied capture directory. Choose a fresh output for each run; do not reuse an existing destination or redirect output through links. The game should not be using the copied files.

Review the generated file before deciding whether to install it manually. Keep existing learning files backed up. Treat generated output as local data rather than release content.

## Why am I getting too many bots after loading a preset?

`randomPUB.cfg` targets 12 total combatants and requests an initial pulse of 11 bots for a one-human lobby. Executing the preset repeatedly in an already populated lobby can request extra bots before the fill manager corrects the count. Capacity, game mode, teams, and fill options also affect the result.

Use the fill commands in [COMMANDS.md](../COMMANDS.md) for a running lobby. `set bots_manage_fill 0` stops automatic refill; it does not promise to remove bots already present. `pub_lobby_bots.cfg` executes the same preset.

## Why does M not open the bot menu?

The preset comments refer to M, but they do not bind it. The menu watches `+actionslot 2` and checks host access. [COMMANDS.md](../COMMANDS.md) shows an explicit M binding. That command replaces your existing M binding and does not grant host privileges. Menu behavior has not been runtime-tested in this preparation.

## How do I quiet the bots or turn off file writes?

`set bots_main_chat 0` mutes through the shared chat gate. To disable only tactical team chatter, use `set bots_chat_team_comms 0`.

To stop the local event/persistence output while keeping in-memory adaptation eligible, use `set bots_learning_eventlog 0` and `set bots_learning_persist 0`. `set bots_learning 0` disables learning updates/application. These options do not delete existing files. Some dvars are read at initialization or periodic refresh, so a map restart or bot respawn may be needed.

The supplied preset enables persistence/event output and personality/learning debug flags. Review those values for your own setup; a preset is not a universal recommendation.

## Can I assign names or expect a particular personality for each bot?

The local personality stays stable during a bot's lifetime. This release does not document a verified console command for assigning individual bot names. The input baseline has an upstream name list, which is not redistributed here. Check the naming mechanism supported by your separately installed IW4x build.

## What information helps a bug report?

Report the exact stage, repository revision, tool/game versions, command or actions, and expected/actual behavior. For a match issue, include map, mode, preset, bot/player counts, and relevant dvar changes. A small synthetic reproduction or a short redacted error excerpt is more useful than a large unfiltered archive.

Do not publish player identifiers, account details, IP addresses, profiles, whole logs, demos, or learned captures. The issue forms ask for the useful setup details without requiring those files. See [CONTRIBUTING.md](../CONTRIBUTING.md).

## Are feature suggestions and setup feedback welcome?

Yes. Open a suggestion with the problem you want solved and a concrete example. Quieter chat, more approachable presets, useful team communication, better documentation, and reviewed compatibility targets are all useful topics. Explain the expected benefit and how you would check it. [The roadmap](ROADMAP.md) separates present behavior from ideas that still need design or testing.
