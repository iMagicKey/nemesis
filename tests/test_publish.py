import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from publish import resolve_game_version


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
