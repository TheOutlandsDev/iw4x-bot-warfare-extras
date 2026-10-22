# Source publication review

Prepared 2026-10-22 for TheOutlandsDev / Connor O'Shea. This repository offers the
original local additions, independent tools, presets and documentation under MIT.
The separately acquired Bot Warfare implementation retains its upstream terms.
The [upstream notice](UPSTREAM_NOTICE.md) describes that boundary.

## What the package provides

- Two review fragments expose 51 wholly added functions, absent from the selected
  local baseline. They are review source, not drop-in standalone scripts.
- A readable recipe records 68 numeric offset edits and insertion text. It omits
  removed upstream source and upstream context hunks.
- An original patcher accepts only the recorded baseline payload fingerprints,
  integrates the additions, and creates a separate IWD when explicitly requested.
- An independent learning-file trainer and two local presets accompany the
  [command guide](COMMANDS.md), setup notes and open contribution/feedback forms.

No complete upstream source, IWD, game/client files, waypoints, map assets, demos,
real event captures or learned player data are part of the source release.
Locally rebuilt output combines upstream and original work; it retains both the
upstream credit/permission notice and the original additions' MIT license.

## Evidence and limits

Private audit receipts record original archive/source hashes and reconstruction
checks outside this repository. [VALIDATION.md](VALIDATION.md) records public
results and limitations. GSC compilation, gameplay, chat pacing, learning quality,
performance and multiplayer remain unverified.

The linked July 2025 tutorial supplies historical background. The local custom
source backups are dated June 2026. This source release is not certified as the
exact historical video revision.

## Inventory

[SOURCE-MANIFEST.json](SOURCE-MANIFEST.json) records exact reviewed source bytes.
The standard-library verifier checks file types, credential/private-path markers,
private network addresses, JSON, relative documentation links and SHA-256 hashes.
It is a bounded content check, not proof of originality or a security audit.

```powershell
python -B tools/verify_source_release.py --write-manifest
python -B tools/verify_source_release.py
```

Regenerate the manifest only after reviewing changes. No complete mod archive or
runtime capture should be added to a public repository or issue.
