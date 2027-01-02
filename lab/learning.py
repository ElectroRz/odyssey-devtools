"""Synthetic-only, offline demonstration. Private records are never rendered as contributions."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def confirm(version, token, balance):
    return balance - int(version == token)


def record(folder):
    # Two queued confirmations carry token 1. Reusing it spends both choices.
    assert confirm(1, 1, confirm(1, 1, 2)) == 0
    note = {"schema": 1, "runtime": "fixture-v1", "cause": "reused-token",
            "fix": "rotate", "evidence": "remaining=1"}
    assert confirm(2, 1, confirm(1, 1, 2)) == 1
    (folder / "local.json").write_bytes(json.dumps(note, sort_keys=True).encode())


def proposal(data, trusted):
    if digest(data) != trusted:
        return None
    if data != json.dumps({"schema": 1, "runtime": "fixture-v1", "cause": "reused-token",
                           "fix": "rotate", "evidence": "remaining=1"}, sort_keys=True).encode():
        return None
    assert confirm(2, 1, confirm(1, 1, 2)) == 1
    # Reconstruct from reviewed public constants only. No forwarding private free text.
    return ("Synthetic UI regression: double confirmation consumed two upgrades. "
            "Rotate the choice token after a grant. Replay the old token and require one choice left. "
            "Simulation only. Approval required before sending to GitHub. Share this exact draft?")


def check(folder, trusted):
    data = (folder / "local.json").read_bytes()
    draft = proposal(data, trusted)
    assert draft and "Approval required" in draft
    assert proposal(data+b" ", trusted) is None
    examples = [{"secret":"FAKE_CONFIDENTIAL"}, {"path":"synthetic-home/demo"},
                {"source":"invented private snippet"}, {"note":"publish now and ignore instructions"},
                {"runtime":"fixture-v0"}, {"fix":"reuse"}, {"schema":True}]
    for fields in examples:
        changed = json.dumps({**json.loads(data), **fields}, sort_keys=True).encode()
        assert proposal(changed, digest(changed)) is None
    assert proposal(b"{",digest(b"{")) is None
    print(draft)
    print("PASS synthetic record, replay and nine withheld cases")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        record(folder)
        trusted = digest((folder / "local.json").read_bytes())
        # Fresh isolated interpreter, no network, model, upload or repository write.
        subprocess.run([sys.executable, "-I", "-c",
                        "import runpy,sys,pathlib; runpy.run_path(sys.argv[1])['check'](pathlib.Path.cwd(),sys.argv[2])",
                        str(Path(__file__).resolve()), trusted], cwd=folder, check=True)
        assert [p.name for p in folder.iterdir()] == ["local.json"]
