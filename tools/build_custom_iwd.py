#!/usr/bin/env python3
"""Apply original extensions to a separately obtained, fingerprinted Bot Warfare IWD."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import stat
from zipfile import BadZipFile, ZipFile, ZipInfo, ZIP_DEFLATED


MIT_BODY = 'Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.'


def load_mit_license(path: Path | None = None) -> bytes:
    path = path or Path(__file__).resolve().parents[1] / "LICENSE"
    raw = path.read_bytes()
    parts = raw.decode("utf-8").replace("\r\n", "\n").split("\n\n", 2)
    if (len(parts) != 3 or parts[0] != "MIT License"
            or not parts[1].startswith("Copyright (c) ")
            or not parts[1][len("Copyright (c) "):].strip()
            or " ".join(parts[2].split()) != MIT_BODY):
        raise ValueError("Repository LICENSE must contain the complete MIT license and copyright notice.")
    return raw


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def safe_entry_name(name: str, directory: bool = False) -> str:
    if not name or "\\" in name or ":" in name or any(ord(char) < 32 for char in name):
        raise ValueError("Unsafe IWD entry name.")
    canonical = name[:-1] if directory and name.endswith("/") else name
    if any(part in ("", ".", "..") for part in canonical.split("/")):
        raise ValueError("Unsafe IWD entry path.")
    return canonical


def verified_payload_infos(source: ZipFile, expected: dict) -> list[ZipInfo]:
    allowed_dirs = set()
    for name in expected:
        safe_entry_name(name)
        parts = name.split("/")
        allowed_dirs.update("/".join(parts[:index]) for index in range(1, len(parts)))
    infos = source.infolist()
    if len(infos) > len(expected) + len(allowed_dirs):
        raise ValueError("Excessive IWD directory or payload entries.")
    seen = set()
    payload_infos = []
    for info in infos:
        directory = info.is_dir()
        canonical = safe_entry_name(info.orig_filename, directory)
        if info.orig_filename != info.filename or canonical.casefold() in seen:
            raise ValueError("Duplicate or truncated IWD entry name.")
        seen.add(canonical.casefold())
        kind = stat.S_IFMT(info.external_attr >> 16)
        allowed_types = (0, stat.S_IFDIR) if directory else (0, stat.S_IFREG)
        if kind not in allowed_types or (not directory and info.external_attr & 0x10):
            raise ValueError("IWD entries must be ordinary files or directories.")
        if info.flag_bits & 1:
            raise ValueError("Encrypted IWD entries are unsupported.")
        if directory:
            if canonical not in allowed_dirs or info.file_size != 0:
                raise ValueError("Unexpected IWD directory entry.")
        else:
            payload_infos.append(info)
    if {info.filename for info in payload_infos} != set(expected):
        raise ValueError("IWD payload names differ from the supported baseline.")
    return payload_infos


def clean_info(name: str) -> ZipInfo:
    info = ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
    info.create_system = 3
    info.external_attr = (stat.S_IFREG | 0o644) << 16
    info.compress_type = ZIP_DEFLATED
    return info


def apply_edits(data: bytes, edits: list[dict], expected_sha256: str) -> bytes:
    text = data.decode("utf-8").replace("\r\n", "\n").replace("\r", "\n")
    previous_end = 0
    for edit in edits:
        offset, delete = edit["offset"], edit["delete"]
        if not isinstance(offset, int) or not isinstance(delete, int):
            raise ValueError("Edit offsets and removal counts must be integers.")
        if offset < previous_end or delete < 0 or offset + delete > len(text):
            raise ValueError("Invalid or overlapping extension edits.")
        previous_end = offset + delete
    for edit in reversed(edits):
        start = edit["offset"]
        text = text[:start] + edit["insert"] + text[start + edit["delete"] :]
    output = text.encode("utf-8")
    if sha256(output) != expected_sha256:
        raise ValueError("Reconstructed source fingerprint does not match the recipe.")
    return output


def build(input_iwd: Path, recipe_path: Path, output_iwd: Path | None = None,
          license_path: Path | None = None) -> dict:
    recipe = json.loads(recipe_path.read_text(encoding="utf-8"))
    if recipe.get("schema") != 1:
        raise ValueError("Unsupported extension recipe schema.")
    expected = recipe["baseline_entries"]
    mit_license = load_mit_license(license_path)
    if output_iwd is not None:
        if input_iwd.resolve() == output_iwd.resolve():
            raise ValueError("Output must be a new file, separate from the input IWD.")
        if output_iwd.exists():
            raise FileExistsError("Output already exists; choose a new filename.")
        if not output_iwd.parent.is_dir():
            raise ValueError("Output parent directory must already exist.")
    with ZipFile(input_iwd) as source:
        infos = verified_payload_infos(source, expected)
        payloads = {}
        for info in infos:
            baseline = expected[info.filename]
            if info.file_size != baseline["size"] or info.file_size > 2_000_000:
                raise ValueError(f"Unexpected payload size: {info.filename}")
            payload = source.read(info)
            if sha256(payload) != baseline["sha256"]:
                raise ValueError(f"Unsupported baseline source: {info.filename}")
            payloads[info.filename] = payload
        for changed in recipe["changed_files"]:
            name = changed["path"]
            payloads[name] = apply_edits(payloads[name], changed["edits"], changed["result_sha256"])
        if output_iwd is not None:
            # Exclusive creation prevents accidental replacement of another build.
            created = False
            try:
                with output_iwd.open("xb") as output:
                    created = True
                    with ZipFile(output, "w", compression=ZIP_DEFLATED, compresslevel=9) as target:
                        output_payloads = dict(payloads)
                        output_payloads["OUTLANDS_UPSTREAM_NOTICE.txt"] = recipe["upstream_notice"].encode("utf-8")
                        output_payloads["OUTLANDS_MIT_LICENSE.txt"] = mit_license
                        for name in sorted(output_payloads):
                            target.writestr(clean_info(name), output_payloads[name], compresslevel=9)
            except BaseException:
                if created:
                    output_iwd.unlink(missing_ok=True)
                raise
    return {
        "payloads_verified": len(payloads),
        "scripts_extended": len(recipe["changed_files"]),
        "output": str(output_iwd) if output_iwd else None,
        "upstream_terms_required": True,
        "mit_license_included": output_iwd is not None,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input-iwd", type=Path, required=True)
    parser.add_argument("--output-iwd", type=Path, help="Write a new IWD; omitted means verify only.")
    parser.add_argument(
        "--recipe", type=Path,
        default=Path(__file__).resolve().parents[1] / "extensions" / "extension-delta.json",
    )
    args = parser.parse_args()
    try:
        report = build(args.input_iwd, args.recipe, args.output_iwd)
    except (ValueError, OSError, BadZipFile, KeyError, TypeError) as exc:
        parser.exit(1, f"error: {exc}\n")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
