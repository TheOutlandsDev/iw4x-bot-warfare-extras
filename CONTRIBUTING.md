# Contributing

Bug reports, setup feedback, useful presets, and feature ideas are welcome. Tell me what you were trying to do and what happened. You do not need to write code to help improve this project.

This repository contains the original local additions and tools for a fingerprinted Bot Warfare 2.3.0 baseline. It is still a development release. The Python tools have offline checks, but the GSC has not been compiled or gameplay-tested during release preparation. A successful rebuild alone does not establish that a bot behavior works in a match.

## Start here

- Read [README.md](README.md) for the build and trainer workflow.
- Use [COMMANDS.md](COMMANDS.md) for the supplied preset and source-derived console options.
- Check [the FAQ](docs/FAQ.md) for baseline, learning, menu, and setup questions.
- Read [UPSTREAM_NOTICE.md](UPSTREAM_NOTICE.md) before sharing a generated IWD.
- Check existing issues before opening a duplicate. Add your own reproduction details to an existing issue when it matches.

The July 27, 2025 installation video is historical context. The preserved local customization backups are dated June 2, 2026. Use the current repository instructions when reporting this release; do not assume that an option shown here existed in the video revision.

## Report a bug or setup problem

Use the bug-report form for crashes, rejected inputs, wrong output, documentation errors, or a setup that does not behave as described. Include:

1. The repository revision, Python version, operating system, and affected tool. For a game report, include your IW4x build and Bot Warfare source/version.
2. The exact command or short sequence of actions, with private paths replaced by placeholders.
3. What you expected and what actually happened, including the first relevant error.
4. Whether this happened during verification, IWD creation, trainer use, game startup, or a match.
5. For a match issue, the map, game mode, player/bot counts, preset, and relevant dvar changes. Say whether it also happens without these extensions.

A fingerprint rejection is useful information. Include the rejected payload name and redacted error text. Do not bypass the fingerprint check, edit the expected hashes to force a match, or attach a complete upstream IWD. A different baseline needs its own reviewed recipe.

Share a small synthetic event CSV or a short redacted error excerpt when that is enough to reproduce the problem. Do not upload whole game logs, demos, profiles, saved learning data, account identifiers, private IP addresses, or screenshots showing them. Keep your original files locally so you can inspect them if needed.

## Suggest an improvement

Use the suggestion form for a feature idea, setup feedback, a useful preset, or a gap in the instructions. Explain the problem first. A concrete example helps: the map/mode you play, the behavior you want to change, and what a successful result would look like.

Useful suggestions include quieter chat, more readable team communication, difficulty presets, safer learning-file handling, compatibility with a specific separately obtained baseline, and clearer first-run instructions. Include a proposed default and any tradeoff, such as extra CPU use, more aggressive bots, or additional file writes. Suggestions are discussion starters, not scheduled commitments; [the roadmap](docs/ROADMAP.md) records the current direction.

## Code and documentation changes

Keep a pull request focused on one behavior or problem. Explain the result, how to reproduce it, how you checked it, and any remaining uncertainty. Include a small example when it makes the change easier to review.

Python 3.10 or later is required. From the repository root:

```powershell
python -B -m unittest discover -s tests -v
python -B .\tools\build_custom_iwd.py --input-iwd 'D:\Downloads\BotWarfare\z_svr_bots.iwd'
```

The first command uses synthetic fixtures. The second is an optional, read-only verification against your own separately acquired baseline; it writes no IWD when `--output-iwd` is omitted. Keep local test output out of the commit. Never add your baseline IWD, generated IWD, game installation, runtime logs, or learned data to a pull request.

For trainer changes, check preview behavior, a new output directory outside the entire capture tree, refusal of existing or linked destinations, the 15-field version-1 CSV format, bounded biases, and repeated-run behavior. Use synthetic events with no real player identifiers.

For extension changes, remember that the two `*_extensions.gsc` files are review fragments. The edit recipe integrates the hooks and defaults into the upstream scripts. Changing a fragment alone does not change the generated IWD. Keep the recipe, affected fragment, expected reconstructed hash, documentation, and applicable tests consistent. Test against the exact fingerprinted baseline; do not replace the supported fingerprints simply to make an unrelated source revision pass.

GSC behavior changes also need an in-game validation report before they can be called gameplay-tested. Record the setup and observation separately from offline Python checks. Do not claim GSC compilation, match behavior, performance, or multiplayer compatibility from source reconstruction alone.

## Authorship and licensing

Submit only work you created or have permission to contribute under the terms that apply to it. Original contributions to this repository are offered under its MIT license. Preserve existing authorship and notices.

Bot Warfare uses its upstream custom permission/credit terms. This project's MIT license does not relicense Bot Warfare, IW4x, Call of Duty, waypoints, or other third-party material. Do not copy full upstream scripts or game assets into a pull request. A generated IWD combines upstream code with these additions and must keep upstream notices and author credits.

Practical feedback is useful even when you cannot provide a complete fix. Clearly separate what you observed, what you suspect, and what you have not tested.
