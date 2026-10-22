# Release preparation validation

Date: 2026-10-22.

- Python source AST parsing passed under Python 3.12.
- Ten offline unittest cases passed using synthetic archives/captures. Checks cover the learning schema and bias clamps, event counts and mean death position, preview defaults, separate output requirements, traversal rejection, repeated deterministic generation, offset bounds, fingerprint checks, IWD output refusal rules, required full MIT license/copyright, and embedded upstream notice. Added regressions cover malicious archive names/directories, duplicate entries, symlink/FIFO/directory payload types, excessive directories, deterministic clean metadata, fresh output directory requirements, hard-link aliases, and directory symlink/reparse aliases. The full suite passed with actual temporary links in the release workspace; the restricted shell required approved execution outside its link-creation sandbox for those tests.
- The local untouched archived IWD matched the earliest pre-edit backup payloads.
- The patcher verified all 14 original payload fingerprints, rebuilt the three extended scripts, and reproduced all 14 current customized payloads (with LF normalization for the three extended files).
- The generated archive included the exact upstream credit/permission notice and full repository MIT license/copyright. It contains sorted regular payloads with fixed metadata and no directory records. Unsupported/unsafe input entries are rejected before copying payloads. The input IWD SHA-256 remained unchanged.
- Two review fragments contain 51 functions absent from the baseline. The recipe carries 68 offset edits containing insertion text and numeric removal counts. It carries no removed upstream source or source context hunks.
- Temporary reconstructed archives and test capture data were removed from the release tree. Malformed event coordinate rows now fail explicitly before output writes, and the current-capture coordinate semantics of `--add-existing` are documented and tested.

Run the independent offline tests from the repository root:

```powershell
python -m unittest discover -s tests -v
```

No game, launcher, server, or mod was run. GSC was not compiled. Live gameplay, menu access, learning usefulness, chat timing, performance, and compatibility with other mods remain unverified. The optional aggregate game-log parser needs validation against the target IW4x log format and is disabled by default.

The tutorial video is historical (July 2025). The selected local source backups are from June 2026; reconstruction does not establish that this is the exact mod revision shown in the video.
