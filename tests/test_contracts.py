"""Synthetic compatibility and artifact probes. No live saves or place files."""
import copy
import io
import json
from pathlib import Path
import unittest
from zipfile import ZipFile

FIXTURE = json.loads((Path(__file__).parent / "fixtures/expansion.json").read_bytes())


def save(profile, writer):
    """Model additive writers that own different fields in one compatible schema."""
    if profile["schema"] != 1:
        raise ValueError("unsupported schema")
    result = copy.deepcopy(profile)
    result["coins"] += 1
    if writer == "candidate":
        result["settings"].setdefault("routeHints", True)
        result.setdefault("claims", {})
    elif writer != "published":
        raise ValueError("unknown writer")
    return json.loads(json.dumps(result))


def package(config):
    stream = io.BytesIO()
    with ZipFile(stream, "w") as artifact:
        artifact.writestr("config.json", json.dumps(config))
    return stream.getvalue()


def inspect_artifact(blob, approved):
    with ZipFile(io.BytesIO(blob)) as artifact:
        actual = json.loads(artifact.read("config.json"))
    if actual != approved:
        raise ValueError("configuration drift")
    flags = actual["flags"]
    for feature, prerequisites in actual["requires"].items():
        if flags[feature] and not all(flags[key] for key in prerequisites):
            raise ValueError("missing prerequisite")
    regions = set(actual["regions"])
    if any(a not in regions or b not in regions for a, b in actual["routes"]):
        raise ValueError("unknown route endpoint")
    reachable = {"spawn"}
    for _ in regions:
        reachable |= {b for a, b in actual["routes"] if a in reachable and flags.get(b, True)}
    if any(enabled and key not in reachable for key, enabled in flags.items()):
        raise ValueError("unreachable region")
    return reachable


class Contracts(unittest.TestCase):
    def test_mixed_writers(self):
        for first, other in [("published", "candidate"), ("candidate", "published")]:
            with self.subTest(first=first):
                profile = FIXTURE[first]
                updated = save(save(profile, other), first)
                self.assertEqual(updated["coins"], profile["coins"] + 2)
                self.assertEqual(updated["settings"], {"routeHints": True, **profile["settings"]})
                self.assertEqual(updated["claims"], profile.get("claims", {}))

    def test_future_schema_fails_closed(self):
        with self.assertRaises(ValueError):
            save({"schema": 2}, "published")

    def test_both_gate_branches(self):
        for enabled in (False, True):
            config = copy.deepcopy(FIXTURE["config"])
            config["flags"]["trial"] = enabled
            self.assertEqual("trial" in inspect_artifact(package(config), config), enabled)

    def test_wrong_packaged_flag(self):
        approved = FIXTURE["config"]
        altered = copy.deepcopy(approved)
        altered["flags"]["trial"] = True
        with self.assertRaisesRegex(ValueError, "drift"):
            inspect_artifact(package(altered), approved)

    def test_orphaned_region(self):
        config = copy.deepcopy(FIXTURE["config"])
        config["routes"].pop(0)
        with self.assertRaisesRegex(ValueError, "unreachable"):
            inspect_artifact(package(config), config)

    def test_invalid_dependency(self):
        config = copy.deepcopy(FIXTURE["config"])
        config["flags"].update(hub=False, trial=True)
        with self.assertRaisesRegex(ValueError, "prerequisite"):
            inspect_artifact(package(config), config)


if __name__ == "__main__":
    unittest.main()
