import json
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from publish import resolve_game_version
from release_request import read_request, release_request


class GameVersionTests(unittest.TestCase):
    def test_exact_name_selects_only_matching_id(self):
        versions = [
            {"id": 101, "name": "1.60.1 Beta"},
            {"id": 123, "name": "1.60.1"},
            {"id": True, "name": "1.60.1"},
        ]
        self.assertEqual(resolve_game_version(versions, "1.60.1"), 123)

    def test_ambiguous_name_requires_explicit_id(self):
        versions = [{"id": n, "name": "1.60.1"} for n in (123, 456)]
        with self.assertRaises(SystemExit):
            resolve_game_version(versions, "1.60.1")
        self.assertEqual(resolve_game_version(versions, "1.60.1", 456), 456)

    def test_id_must_match_exact_name(self):
        versions = [{"id": 123, "name": "1.60.1"}, {"id": 456, "name": "1.61.0"}]
        with self.assertRaises(SystemExit):
            resolve_game_version(versions, "1.60.1", 456)
        with self.assertRaises(SystemExit):
            resolve_game_version(versions, "Forever 1.60.1")

    def test_malformed_response_is_rejected(self):
        with self.assertRaises(SystemExit):
            resolve_game_version({"error": "invalid"}, "1.60.1")


class ReleaseRequestTests(unittest.TestCase):
    def test_only_a_new_request_for_the_current_version_is_accepted(self):
        relative = ".github/curseforge-releases/0.1.3-beta.json"
        request = release_request([f"A\t{relative}"], "0.1.3-beta")
        self.assertTrue(request.as_posix().endswith(relative))

        rejected = [
            [f"M\t{relative}"],
            [f"A\t{relative}", "M\tNemesis/UI.lua"],
            ["A\t.github/curseforge-releases/0.1.4-beta.json"],
        ]
        for changes in rejected:
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                release_request(changes, "0.1.3-beta")

    def test_alpha_source_cannot_request_publication(self):
        with self.assertRaises(ValueError):
            release_request(["A\t.github/curseforge-releases/0.1.6-alpha.json"], "0.1.6-alpha")

    def test_approval_and_single_line_inputs(self):
        with TemporaryDirectory() as directory:
            path = Path(directory) / "request.json"
            request = {"approved": True, "channel": "beta", "game_version": "1.60.1"}
            path.write_text(json.dumps(request), encoding="utf-8")
            self.assertEqual(read_request(path), ("beta", "1.60.1"))

            for overrides in [{"approved": "true"}, {"channel": "alpha"}, {"channel": "release"}, {"channel": "nightly"}, {"game_version": "1.60.1\nchannel=release"}]:
                with self.subTest(overrides=overrides), self.assertRaises(ValueError):
                    path.write_text(json.dumps(request | overrides), encoding="utf-8")
                    read_request(path)
