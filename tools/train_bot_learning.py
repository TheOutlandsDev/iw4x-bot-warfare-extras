#!/usr/bin/env python3
"""Preview or build map learning CSVs from a copied Bot Warfare capture.

Writes require --write and a separate --output-dir. Input captures remain unchanged.
"""

from __future__ import annotations

import argparse
import csv
import re
import stat
from dataclasses import dataclass
from pathlib import Path


def clamp(value: int, low: int, high: int) -> int:
    return max(low, min(high, value))


@dataclass
class Learning:
    kills: int = 0
    deaths: int = 0
    damage: int = 0
    stucks: int = 0
    objectives: int = 0
    camp_bias: int = 0
    follow_bias: int = 0
    nade_bias: int = 0
    strafe_bias: int = 0
    sprint_bias: int = 0
    caution_bias: int = 0
    death_x: int = 0
    death_y: int = 0
    death_z: int = 0

    @classmethod
    def read(cls, path: Path) -> "Learning":
        if not path.exists():
            return cls()

        line = path.read_text(encoding="utf-8", errors="ignore").splitlines()
        if not line:
            return cls()

        parts = line[0].split(",")
        if len(parts) < 15 or parts[0] != "1":
            return cls()

        try:
            nums = [int(float(part or 0)) for part in parts[1:15]]
        except (ValueError, OverflowError) as exc:
            raise ValueError(f"Invalid numeric learning data in {path}.") from exc
        return cls(*nums)

    def write(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        values = [
            "1",
            self.kills,
            self.deaths,
            self.damage,
            self.stucks,
            self.objectives,
            clamp(self.camp_bias, -25, 25),
            clamp(self.follow_bias, -25, 25),
            clamp(self.nade_bias, -25, 25),
            clamp(self.strafe_bias, -25, 25),
            clamp(self.sprint_bias, -25, 25),
            clamp(self.caution_bias, -25, 25),
            self.death_x,
            self.death_y,
            self.death_z,
        ]
        with path.open("x", encoding="utf-8") as output:
            output.write(",".join(str(value) for value in values) + "\n")


def is_link_or_reparse(path: Path) -> bool:
    try:
        status = path.lstat()
    except FileNotFoundError:
        return False
    return stat.S_ISLNK(status.st_mode) or bool(getattr(status, "st_file_attributes", 0) & 0x400)


def prepare_output_directory(output_dir: Path, input_root: Path) -> Path:
    output_dir = output_dir.absolute()
    for path in (output_dir, *output_dir.parents):
        if is_link_or_reparse(path):
            raise ValueError("Output path and its ancestors must not contain symlinks or reparse points.")
    resolved_output = output_dir.resolve()
    resolved_input = input_root.resolve()
    if resolved_output == resolved_input or resolved_input in resolved_output.parents:
        raise ValueError("Output directory must be outside the input capture tree.")
    if output_dir.exists():
        raise FileExistsError("Output directory already exists; choose a new directory.")
    if not output_dir.parent.is_dir():
        raise ValueError("Output parent directory must already exist.")
    output_dir.mkdir(exist_ok=False)
    return output_dir


def write_generated(learning: Learning, target: Path, input_files: list[Path]) -> None:
    for parent in target.parents:
        if is_link_or_reparse(parent):
            raise ValueError("Output ancestors must not contain symlinks or reparse points.")
    if is_link_or_reparse(target):
        raise ValueError("Output file must not be a symlink or reparse point.")
    if target.exists():
        for source in input_files:
            if source.exists() and target.samefile(source):
                raise ValueError("Output file aliases an input file.")
        raise FileExistsError("Output file already exists; choose a new output directory.")
    # Exclusive creation also refuses a linked/existing leaf introduced after the checks.
    learning.write(target)


def parse_games_log(path: Path) -> Learning:
    learning = Learning()
    if not path.exists():
        return learning

    for raw in path.read_text(encoding="utf-8", errors="ignore").splitlines():
        fields = raw.strip().split(";")
        if len(fields) < 2:
            continue

        prefix = fields[0].split()
        if not prefix:
            continue

        event = prefix[-1]
        parts = fields[1:]

        if event == "K" and len(parts) >= 10:
            attacker_guid = parts[0]
            victim_guid = parts[4]
            if attacker_guid.startswith("bot"):
                learning.kills += 1
            if victim_guid.startswith("bot"):
                learning.deaths += 1
        elif event == "D" and len(parts) >= 11:
            attacker_guid = parts[0]
            if attacker_guid.startswith("bot"):
                try:
                    learning.damage += int(float(parts[9]))
                except (ValueError, OverflowError):
                    pass

    return learning


def parse_event_samples(path: Path) -> Learning:
    learning = Learning()
    death_points: list[tuple[int, int, int]] = []

    if not path.exists():
        return learning

    with path.open("r", encoding="utf-8", errors="ignore", newline="") as handle:
        for row_number, row in enumerate(csv.reader(handle), start=1):
            if len(row) < 4:
                continue

            kind = row[0]
            try:
                point = (int(float(row[1])), int(float(row[2])), int(float(row[3])))
            except (ValueError, OverflowError) as exc:
                raise ValueError(f"Invalid event coordinates at row {row_number} in {path}.") from exc

            if kind == "kill":
                learning.kills += 1
            elif kind == "death":
                learning.deaths += 1
                death_points.append(point)
            elif kind == "stuck":
                learning.stucks += 1
            elif kind == "objective":
                learning.objectives += 1

    if death_points:
        learning.death_x = sum(point[0] for point in death_points) // len(death_points)
        learning.death_y = sum(point[1] for point in death_points) // len(death_points)
        learning.death_z = sum(point[2] for point in death_points) // len(death_points)

    return learning


def combine(existing: Learning, log_data: Learning, event_data: Learning) -> Learning:
    trained = Learning()
    trained.kills = existing.kills + log_data.kills + event_data.kills
    trained.deaths = existing.deaths + log_data.deaths + event_data.deaths
    trained.damage = existing.damage + log_data.damage + event_data.damage
    trained.stucks = existing.stucks + log_data.stucks + event_data.stucks
    trained.objectives = existing.objectives + log_data.objectives + event_data.objectives

    if event_data.deaths:
        trained.death_x = event_data.death_x
        trained.death_y = event_data.death_y
        trained.death_z = event_data.death_z
    else:
        trained.death_x = existing.death_x
        trained.death_y = existing.death_y
        trained.death_z = existing.death_z

    kills = log_data.kills + event_data.kills
    deaths = log_data.deaths + event_data.deaths
    stucks = log_data.stucks + event_data.stucks
    objectives = log_data.objectives + event_data.objectives
    damage = log_data.damage + event_data.damage

    camp = existing.camp_bias
    follow = existing.follow_bias
    nade = existing.nade_bias
    strafe = existing.strafe_bias
    sprint = existing.sprint_bias
    caution = existing.caution_bias

    if deaths > kills:
        diff = deaths - kills
        camp += min(10, diff // 4 + 1)
        follow += min(8, diff // 5 + 1)
        sprint -= min(8, diff // 5 + 1)
        caution += min(12, diff // 3 + 1)
    elif kills > deaths:
        diff = kills - deaths
        strafe += min(8, diff // 5 + 1)
        sprint += min(6, diff // 7 + 1)
        caution -= min(8, diff // 6 + 1)

    if stucks:
        camp += min(6, stucks // 3 + 1)
        follow += min(8, stucks // 2 + 1)
        strafe -= min(5, stucks // 4 + 1)
        sprint -= min(8, stucks // 2 + 1)
        caution += min(8, stucks // 3 + 1)

    if objectives:
        follow += min(8, objectives // 3 + 1)
        nade += min(6, objectives // 5 + 1)
        sprint += min(4, objectives // 8 + 1)
        caution -= min(4, objectives // 8 + 1)

    if damage > 2000 and kills:
        strafe += 2
        caution -= 1

    trained.camp_bias = clamp(camp, -25, 25)
    trained.follow_bias = clamp(follow, -25, 25)
    trained.nade_bias = clamp(nade, -25, 25)
    trained.strafe_bias = clamp(strafe, -25, 25)
    trained.sprint_bias = clamp(sprint, -25, 25)
    trained.caution_bias = clamp(caution, -25, 25)
    return trained


def discover_maps(learning_dir: Path, explicit_map: str | None) -> list[str]:
    if explicit_map:
        return [explicit_map]

    maps = {path.name[: -len("_events.csv")] for path in learning_dir.glob("*_events.csv")}
    maps.update(path.name[: -len("_learn.csv")] for path in learning_dir.glob("*_learn.csv"))
    return sorted(maps)


def main() -> int:
    parser = argparse.ArgumentParser(description="Train Bot Warfare map learning files.")
    parser.add_argument("--mod-dir", type=Path, required=True, help="Copied mod/capture directory to read.")
    parser.add_argument("--map", dest="map_name", help="Map name, for example mp_rust.")
    parser.add_argument("--use-game-log", action="store_true", help="Also use aggregate logs/games_mp.log combat data.")
    parser.add_argument("--dry-run", action="store_true", help="Explicit preview (the default).")
    parser.add_argument("--write", action="store_true", help="Write generated CSV files to --output-dir.")
    parser.add_argument("--output-dir", type=Path, help="New unlinked directory outside the input capture tree.")
    parser.add_argument("--add-existing", action="store_true", help="Add existing counters/biases; repeated inputs will count again.")
    args = parser.parse_args()

    if args.write and args.dry_run:
        parser.error("--write and --dry-run cannot be combined")
    if args.write and args.output_dir is None:
        parser.error("--write requires --output-dir")
    mod_dir = args.mod_dir
    if not mod_dir.is_dir():
        parser.error("--mod-dir must name an existing copied capture directory")
    learning_dir = mod_dir / "scriptdata" / "learning"
    maps = discover_maps(learning_dir, args.map_name)
    if not maps:
        raise SystemExit("No map specified and no learning event files were found.")

    if any(re.fullmatch(r"[A-Za-z0-9_-]+", name) is None for name in maps):
        parser.error("map names may contain only letters, numbers, underscores, and hyphens")
    if args.use_game_log and len(maps) != 1:
        parser.error("aggregate game-log counts can only be assigned to one explicitly selected map")
    try:
        log_data = parse_games_log(mod_dir / "logs" / "games_mp.log") if args.use_game_log else Learning()
        results = []
        input_files = [mod_dir / "logs" / "games_mp.log"]
        for map_name in maps:
            learn_path = learning_dir / f"{map_name}_learn.csv"
            events_path = learning_dir / f"{map_name}_events.csv"
            input_files.extend((learn_path, events_path))
            existing = Learning.read(learn_path) if args.add_existing else Learning()
            trained = combine(existing, log_data, parse_event_samples(events_path))
            results.append((map_name, trained))
        output_dir = prepare_output_directory(args.output_dir, mod_dir) if args.write else None
        for map_name, trained in results:
            if not args.write:
                print(f"{map_name}: {trained}")
            else:
                output_path = output_dir / f"{map_name}_learn.csv"
                write_generated(trained, output_path, input_files)
                print(f"wrote {output_path}")
    except (ValueError, OSError) as exc:
        parser.error(str(exc))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
