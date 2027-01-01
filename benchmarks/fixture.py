"""Prepare isolated pairs or calibrate scoring with synthetic edits. Never invoke an agent."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
EXAMPLES = ROOT / "examples"
MUTATIONS = ("if last == 2 and checkpoint == 2 then return 2, 10 end",
             "if #rewards == 0 then return 1, 1 end")


def prepare(target, client):
    target.mkdir(exist_ok=False)
    prompt = next(line[2:] for line in (ROOT / "benchmarks/README.md").read_text(encoding="utf8").splitlines()
                  if line.startswith("> Extend spec.luau"))
    (target / "prompt.txt").write_text(prompt+"\n", encoding="utf8")
    for arm in ("control", "treatment"):
        folder = target / arm
        folder.mkdir()
        for name in ("spec.luau", "Reward.luau"):
            shutil.copyfile(EXAMPLES / name, folder / name)
        if arm=="treatment":
            path = Path(".agents" if client=="codex" else ".claude", "skills/roblox-testing")
            shutil.copytree(ROOT / path, folder / path)


def calibrate():
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp) / "pair"
        prepare(root, "codex")
        baseline = (EXAMPLES / "spec.luau").read_text()
        extra = """
local last = advance(0,1,rewards)
last = advance(last,2,rewards)
local same,paid = advance(last,2,rewards)
assert(same==2 and paid==0, "replay")
local state,empty = advance(0,1,{})
assert(state==0 and empty==0, "empty")
"""
        for arm in ("control","treatment"):
            folder = root / arm
            original = (folder / "Reward.luau").read_text()
            for spec in (baseline, baseline+extra):
                (folder / "spec.luau").write_text(spec)
                for index, fault in enumerate(("",*MUTATIONS)):
                    code = original.replace("    if checkpoint", "    "+fault+"\n    if checkpoint",1)
                    (folder / "Reward.luau").write_text(code)
                    proc = subprocess.run(["lune","run","spec.luau"],cwd=folder,capture_output=True,timeout=20)
                    if index and spec!=baseline:
                        assert proc.returncode and (b"replay" if index==1 else b"empty") in proc.stderr, proc.stderr
                    else:
                        assert proc.returncode==0,proc.stderr
        print("PASS scoring calibration only. Both arms: original caught 0/2, synthetic extension 2/2.")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pair", type=Path)
    parser.add_argument("--client", choices=("codex","claude"), default="codex")
    args=parser.parse_args()
    if args.pair:
        prepare(args.pair,args.client)
    else:
        calibrate()
