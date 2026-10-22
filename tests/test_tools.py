"""Offline checks using synthetic captures and synthetic upstream-like input only."""

import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import warnings
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


trainer = load("extras_trainer", ROOT / "tools" / "train_bot_learning.py")
patcher = load("extras_patcher", ROOT / "tools" / "build_custom_iwd.py")


class ToolTests(unittest.TestCase):
    def setUp(self):
        validation = ROOT / ".validation"
        validation.mkdir(exist_ok=True)
        self.temp = tempfile.TemporaryDirectory(dir=validation)
        self.work = Path(self.temp.name)

    def tearDown(self):
        self.temp.cleanup()

    def test_learning_schema_clamp_and_roundtrip(self):
        path = self.work / "map_learn.csv"
        trainer.Learning(kills=3, deaths=5, caution_bias=99, camp_bias=-99).write(path)
        values = path.read_text().strip().split(",")
        self.assertEqual(len(values), 15)
        self.assertEqual(values[0], "1")
        result = trainer.Learning.read(path)
        self.assertEqual((result.kills, result.deaths), (3, 5))
        self.assertEqual((result.caution_bias, result.camp_bias), (25, -25))

    def test_event_schema_and_mean_death_point(self):
        path = self.work / "events.csv"
        path.write_text("death,10,20,30,synthetic,1\ndeath,20,40,60,synthetic,2\n"
                        "kill,1,2,3,synthetic,3\nstuck,1,2,3,synthetic,4\n"
                        "objective,1,2,3,synthetic,5\nignored,row\n")
        result = trainer.parse_event_samples(path)
        self.assertEqual((result.kills, result.deaths, result.stucks, result.objectives), (1, 2, 1, 1))
        self.assertEqual((result.death_x, result.death_y, result.death_z), (15, 30, 45))

    def test_training_preview_write_and_path_guards(self):
        capture = self.work / "capture"
        learning = capture / "scriptdata" / "learning"
        learning.mkdir(parents=True)
        event_file = learning / "mp_demo_events.csv"
        event_file.write_text("death,10,20,30,synthetic,1\n")
        before = event_file.read_bytes()
        command = [sys.executable, str(ROOT / "tools" / "train_bot_learning.py"),
                   "--mod-dir", str(capture), "--map", "mp_demo"]
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        preview = subprocess.run(command, capture_output=True, text=True, env=env)
        self.assertEqual(preview.returncode, 0, preview.stderr)
        self.assertFalse((learning / "mp_demo_learn.csv").exists())
        rejected = subprocess.run(command + ["--write"], capture_output=True, env=env)
        self.assertNotEqual(rejected.returncode, 0)
        rejected = subprocess.run(command + ["--write", "--output-dir", str(learning)], capture_output=True, env=env)
        self.assertNotEqual(rejected.returncode, 0)
        output = self.work / "generated"
        written = subprocess.run(command + ["--write", "--output-dir", str(output)], capture_output=True, text=True, env=env)
        self.assertEqual(written.returncode, 0, written.stderr)
        first = (output / "mp_demo_learn.csv").read_bytes()
        repeated = subprocess.run(command + ["--write", "--output-dir", str(output)], capture_output=True, env=env)
        self.assertNotEqual(repeated.returncode, 0)
        self.assertEqual((output / "mp_demo_learn.csv").read_bytes(), first)
        second_output = self.work / "generated-again"
        subprocess.run(command + ["--write", "--output-dir", str(second_output)], check=True, capture_output=True, env=env)
        self.assertEqual((second_output / "mp_demo_learn.csv").read_bytes(), first)
        self.assertEqual(event_file.read_bytes(), before)
        self.assertFalse((learning / "mp_demo_learn.csv").exists())
        traversal = command[:-1] + ["../escape"]
        self.assertNotEqual(subprocess.run(traversal, capture_output=True, env=env).returncode, 0)

    def test_trainer_new_output_tree_and_alias_guards(self):
        capture = self.work / "capture"
        capture.mkdir()
        with self.assertRaises(ValueError):
            trainer.prepare_output_directory(capture / "generated", capture)
        with self.assertRaises(FileExistsError):
            trainer.prepare_output_directory(self.work, capture)
        linked = self.work / "simulated-link"
        with patch.object(trainer, "is_link_or_reparse", side_effect=lambda path: path == linked):
            with self.assertRaises(ValueError):
                trainer.prepare_output_directory(linked / "new-output", capture)
        source = capture / "mp_demo_events.csv"
        source.write_text("death,10,20,30,synthetic,1\n")
        output = self.work / "generated"
        output.mkdir()
        leaf = output / "mp_demo_learn.csv"
        os.link(source, leaf)
        before = source.read_bytes()
        with self.assertRaises(ValueError):
            trainer.write_generated(trainer.Learning(), leaf, [source])
        with self.assertRaises(FileExistsError):
            trainer.Learning().write(leaf)
        self.assertEqual(source.read_bytes(), before)

    def test_trainer_real_directory_alias_when_supported(self):
        capture = self.work / "capture"
        capture.mkdir()
        alias = self.work / "alias"
        try:
            alias.symlink_to(capture, target_is_directory=True)
        except OSError:
            if os.name != "nt":
                self.skipTest("Directory symlink creation is unavailable.")
            # A junction exercises Windows reparse-point handling without symlink privilege.
            result = subprocess.run(["cmd", "/c", "mklink", "/J", str(alias), str(capture)],
                                    capture_output=True)
            if result.returncode:
                self.skipTest("Directory symlink/junction creation is unavailable.")
        self.assertTrue(trainer.is_link_or_reparse(alias))
        with self.assertRaises(ValueError):
            trainer.prepare_output_directory(alias / "new-output", capture)
        with self.assertRaises(ValueError):
            trainer.write_generated(trainer.Learning(), alias / "new.csv", [])
        self.assertFalse((capture / "new-output").exists())
        self.assertFalse((capture / "new.csv").exists())

    def test_malformed_numeric_inputs_and_existing_coordinate_semantics(self):
        events = self.work / "events.csv"
        for value in ("bad", "inf", "nan"):
            events.write_text(f"death,{value},20,30,synthetic,1\n")
            with self.subTest(value=value), self.assertRaises(ValueError):
                trainer.parse_event_samples(events)
        existing_path = self.work / "existing.csv"
        existing_path.write_text("1,inf," + ",".join(["0"] * 13) + "\n")
        with self.assertRaises(ValueError):
            trainer.Learning.read(existing_path)
        result = trainer.combine(trainer.Learning(deaths=10, death_x=100), trainer.Learning(),
                                 trainer.Learning(deaths=2, death_x=20, death_y=30, death_z=40))
        self.assertEqual(result.deaths, 12)
        self.assertEqual((result.death_x, result.death_y, result.death_z), (20, 30, 40))

    def fixture_recipe(self):
        original = b"alpha\r\nomega\r\n"
        desired = b"alpha\nextension\nomega\n"
        recipe = {
            "schema": 1,
            "baseline_entries": {"demo.gsc": {"sha256": patcher.sha256(original), "size": len(original)}},
            "changed_files": [{"path": "demo.gsc", "result_sha256": patcher.sha256(desired),
                               "edits": [{"offset": 6, "delete": 0, "insert": "extension\n"}]}],
            "upstream_notice": "Synthetic fixture upstream credit.",
        }
        recipe_path = self.work / "recipe.json"
        recipe_path.write_text(json.dumps(recipe))
        input_iwd = self.work / "baseline.iwd"
        with ZipFile(input_iwd, "w") as archive:
            archive.writestr("demo.gsc", original)
        return input_iwd, recipe_path, desired

    def test_patcher_verify_build_notice_and_refusals(self):
        baseline, recipe, desired = self.fixture_recipe()
        report = patcher.build(baseline, recipe)
        self.assertEqual(report["scripts_extended"], 1)
        self.assertIsNone(report["output"])
        before = baseline.read_bytes()
        output = self.work / "custom.iwd"
        patcher.build(baseline, recipe, output)
        with ZipFile(output) as archive:
            self.assertEqual(archive.read("demo.gsc"), desired)
            self.assertIn(b"Synthetic fixture", archive.read("OUTLANDS_UPSTREAM_NOTICE.txt"))
            self.assertEqual(archive.read("OUTLANDS_MIT_LICENSE.txt"), (ROOT / "LICENSE").read_bytes())
        self.assertEqual(baseline.read_bytes(), before)
        with self.assertRaises(FileExistsError):
            patcher.build(baseline, recipe, output)
        with self.assertRaises(ValueError):
            patcher.build(baseline, recipe, baseline)
        with ZipFile(baseline, "w") as archive:
            archive.writestr("demo.gsc", b"unexpected source")
        with self.assertRaises(ValueError):
            patcher.build(baseline, recipe)

    def test_offset_bounds_and_result_fingerprint(self):
        with self.assertRaises(ValueError):
            patcher.apply_edits(b"demo\n", [{"offset": 90, "delete": 0, "insert": "x"}], "unused")
        with self.assertRaises(ValueError):
            patcher.apply_edits(b"demo\n", [], hashlib.sha256(b"different").hexdigest())

    def test_patcher_rejects_unsafe_names_types_and_duplicate_entries(self):
        baseline, recipe_path, _ = self.fixture_recipe()
        recipe = json.loads(recipe_path.read_text())
        original = b"alpha\r\nomega\r\n"
        recipe["baseline_entries"] = {"maps/mp/demo.gsc": recipe["baseline_entries"]["demo.gsc"]}
        recipe["changed_files"][0]["path"] = "maps/mp/demo.gsc"
        recipe_path.write_text(json.dumps(recipe))
        for name in ("../escape/", "/absolute/", "C:/drive/", "maps\\backslash/", "maps/./"):
            with self.subTest(name=name):
                with ZipFile(baseline, "w") as archive:
                    archive.writestr("maps/mp/demo.gsc", original)
                    archive.writestr(name, b"")
                with self.assertRaises(ValueError):
                    patcher.build(baseline, recipe_path)
        for mode in (stat.S_IFLNK | 0o777, stat.S_IFIFO | 0o600, stat.S_IFDIR | 0o755):
            with self.subTest(mode=mode):
                special = ZipInfo("maps/mp/demo.gsc")
                special.create_system = 3
                special.external_attr = mode << 16
                with ZipFile(baseline, "w") as archive:
                    archive.writestr(special, original)
                with self.assertRaises(ValueError):
                    patcher.build(baseline, recipe_path)
        for duplicate in ("maps/", "maps/mp/demo.gsc"):
            with self.subTest(duplicate=duplicate), warnings.catch_warnings():
                warnings.simplefilter("ignore", UserWarning)
                with ZipFile(baseline, "w") as archive:
                    archive.writestr("maps/mp/demo.gsc", original)
                    archive.writestr(duplicate, b"")
                    archive.writestr(duplicate, b"")
                with self.assertRaises(ValueError):
                    patcher.build(baseline, recipe_path)
        with ZipFile(baseline, "w") as archive:
            archive.writestr("maps/mp/demo.gsc", original)
            for index in range(80):
                archive.writestr(f"extra-{index}/", b"")
        with self.assertRaises(ValueError):
            patcher.build(baseline, recipe_path)

    def test_patcher_clean_deterministic_metadata_and_required_license(self):
        baseline, recipe, desired = self.fixture_recipe()
        decorated = ZipInfo("demo.gsc", date_time=(2025, 6, 1, 2, 3, 4))
        decorated.create_system = 3
        decorated.external_attr = (stat.S_IFREG | 0o4777) << 16
        decorated.comment = b"input metadata"
        decorated.extra = b"\xfe\xca\x02\x00ok"
        with ZipFile(baseline, "w") as archive:
            archive.comment = b"input archive comment"
            archive.writestr(decorated, b"alpha\r\nomega\r\n")
        outputs = [self.work / "first.iwd", self.work / "second.iwd"]
        for output in outputs:
            patcher.build(baseline, recipe, output)
        self.assertEqual(outputs[0].read_bytes(), outputs[1].read_bytes())
        with ZipFile(outputs[0]) as archive:
            self.assertEqual(archive.comment, b"")
            self.assertEqual(archive.read("demo.gsc"), desired)
            for info in archive.infolist():
                self.assertFalse(info.is_dir())
                self.assertEqual(info.date_time, (1980, 1, 1, 0, 0, 0))
                self.assertEqual(info.external_attr >> 16, stat.S_IFREG | 0o644)
                self.assertEqual((info.extra, info.comment), (b"", b""))
        for license_path in (self.work / "missing-license", self.work / "invalid-license"):
            if license_path.name.startswith("invalid"):
                license_path.write_text("MIT License\n\nmissing grant and copyright")
            blocked_output = self.work / (license_path.name + ".iwd")
            with self.subTest(license=str(license_path)), self.assertRaises((ValueError, OSError)):
                patcher.build(baseline, recipe, blocked_output, license_path=license_path)
            self.assertFalse(blocked_output.exists())


if __name__ == "__main__":
    unittest.main()
