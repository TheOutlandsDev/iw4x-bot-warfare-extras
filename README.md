# IW4x Bot Warfare local extensions and tools

Original local additions for the fingerprinted IW4 Bot Warfare 2.3.0 source baseline: stable bot personalities, bounded map-learning heuristics, a Q3-style aggression/strafe preset, paced chat replies, and team communication hooks. This folder also contains an independent Python learning-file trainer and the `randomPUB.cfg` / `pub_lobby_bots.cfg` presets.

Suggestions, setup questions, bug reports and improvements are welcome. Tell us
what you tried, what you expected, and what would make the mod more useful or
enjoyable. You do not need to write code to contribute.

Start with the [command reference](COMMANDS.md), [FAQ and troubleshooting](docs/FAQ.md),
[roadmap and ideas](docs/ROADMAP.md), and [contribution guide](CONTRIBUTING.md).
Use the repository's Issues tab for a bug report or suggestion; the forms help
collect useful details without requesting private logs or player data.

The MIT license covers the original extensions/tools/presets/documentation. Bot Warfare retains INeedGames / ineedbots authorship and its upstream custom permission/credit terms. Read [UPSTREAM_NOTICE.md](UPSTREAM_NOTICE.md) before distributing a generated IWD. The generated IWD combines both sets of terms; it cannot be advertised as wholly MIT.

No upstream IWD, complete upstream GSC implementation, waypoints, game files, demos, live logs, or learned player data are bundled. Obtain Bot Warfare separately from [ineedbots/iw4_bot_warfare](https://github.com/ineedbots/iw4_bot_warfare). Historical [iw4x/iw4x-bot-warfare](https://github.com/iw4x/iw4x-bot-warfare) links may redirect there. IW4x is a separate dependency available from [iw4x.dev](https://iw4x.dev/).

## Build a customized IWD without changing a game installation

Requires Python 3.10 or later, with no third-party packages. From this directory, first check a separately acquired baseline:

```powershell
python .\tools\build_custom_iwd.py --input-iwd 'D:\Downloads\BotWarfare\z_svr_bots.iwd'
```

The default verifies the source fingerprints and reconstructs the customized payloads in memory. It writes no files. To build a separate output:

```powershell
New-Item -ItemType Directory -Path .\build
python .\tools\build_custom_iwd.py --input-iwd 'D:\Downloads\BotWarfare\z_svr_bots.iwd' --output-iwd '.\build\z_svr_bots.iwd'
```

The patcher verifies all 14 expected payloads, applies original offset edits, verifies the three reconstructed script hashes, preserves unchanged upstream payload bytes and author headers, and includes both the upstream notice and the full repository MIT license/copyright in the generated IWD. A missing or incomplete root `LICENSE` is rejected before output creation. Every input entry is checked for unsafe paths, duplicate names, special-file types, and unexpected/excessive directories. The builder omits directory records and emits sorted payloads with fixed regular-file metadata; input timestamps, permissions, flags, comments, and extra fields are not carried into the output. It refuses an unfamiliar baseline, modified input, an existing output file, or an in-place output. Only the three changed GSC files receive normalized LF line endings. The recipe contains insertion text and numeric edit locations; it does not ship removed upstream lines or upstream context hunks. The two `*_extensions.gsc` files expose 51 wholly added functions for review; use the patcher to integrate their hooks and dvar defaults.

This baseline is the local original v2.3.0 payload set, independently matched against the untouched archived mod. Version labels alone do not establish a fingerprint match. An upstream download with different contents will be rejected and needs a separately reviewed recipe.

After making your own backup and closing the game, install a generated IWD in your separately installed `mods/mp_bots` directory and copy the two `presets/*.cfg` files to that directory. This preparation pass did not install or run anything. See [COMMANDS.md](COMMANDS.md) for console commands.

## Learning-file trainer

Run against a copied capture directory containing `scriptdata/learning/<map>_events.csv`. Preview is the default:

```powershell
python .\tools\train_bot_learning.py --mod-dir '.\capture-copy' --map mp_rust
python .\tools\train_bot_learning.py --mod-dir '.\capture-copy' --map mp_rust --write --output-dir '.\generated-learning'
```

The output directory must be new, outside the entire input capture tree, and have an existing parent directory. The path and its ancestors must contain no symlinks, Windows junctions, or other reparse points. Existing output directories/files are rejected. Files are created exclusively, with alias checks, so an existing input or generated file cannot be overwritten. Use a fresh output directory for each run. Generated files contain version `1`, five counters, six biases clamped to -25..25, and a three-coordinate mean death position. Event rows use the local extension format `kind,x,y,z,role,time`, with `kill`, `death`, `stuck`, and `objective` kinds. These are rule-based updates. Malformed numeric event coordinates cause an explicit error before output creation. The input captures remain unchanged.

By default, counters are rebuilt from the selected events, making repeated runs on the same inputs deterministic. `--add-existing` adds the existing counters/biases; repeating it on the same events counts them again. Its coordinate summary uses the mean death position from the current event capture when available, or retains the previous summary when the current capture has no deaths. It does not compute a historical weighted coordinate mean: the v1 schema has no separate coordinate sample count. The optional legacy `--use-game-log` path uses aggregate `logs/games_mp.log` data and is restricted to one selected map. Its combat-field interpretation has not been validated against a live IW4x log dialect; keep it off unless you verify that format. Combining overlapping event/game logs can count the same encounter twice. Existing learned files may already include those events.

## Privacy and maturity

No network/upload feature is implemented. Read-only tools still consume user-selected files; raw game logs can contain player names/identifiers. Keep captures and learned data outside public repositories. The shipped fixtures are synthetic. Debug/persistence options in the preset cause the game itself to write learning/event files when a user runs it.

Source reconstruction and offline Python checks passed; no game was launched. GSC was not compiled or gameplay-tested, and live AI/chat behavior, save compatibility, and performance remain unverified. See [VALIDATION.md](VALIDATION.md).

## Local provenance

The untouched archived IWD and the earliest preserved pre-edit backup have identical payloads. Only `_bot.gsc`, `_bot_script.gsc`, and `_bot_chat.gsc` differ in the current local IWD. Those upstream files retain INeedGames headers. The independent trainer and preset files are absent from the untouched mod ZIP. Release extraction retained only the original added functions/edit payloads, independent tools, and presets, with upstream credits carried separately.

Historical tutorial supplied by the owner (published July 27, 2025): [How to Install MW2 Bot Warfare Mod 2009](https://www.youtube.com/watch?v=eRhiEzNxe0A&t=136s), Coping With Connor. The local customization backups are dated June 2, 2026; this release does not claim to reproduce the video revision. The command details here are derived from the installed configuration and GSC implementation.
