"""Disposable lab runner and two-process checkpoint exercise. No external service."""
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
TASKS = ("combat", "horde", "bots", "modal")


def fingerprint(root):
    return {p.relative_to(root).as_posix(): sha256(p.read_bytes()).hexdigest()
            for p in sorted(root.rglob("*.luau"))}


def execute(root, task):
    if task not in TASKS:
        raise ValueError("Unknown task")
    result = subprocess.run(["lune", "run", f"lab/{task}.luau"], cwd=root, check=True,
                            timeout=30, capture_output=True, text=True)
    if not result.stdout.strip():
        raise RuntimeError("Empty evidence")
    print(result.stdout, end="")
    return result.stdout


def session(root, action):
    record = root / "checkpoint.json"
    contract = {"schema": 1, "allowed": ["read synthetic fixture", "run Lune"],
                "forbidden": ["publish", "private access"], "inputs": fingerprint(root),
                "done": "combat", "next": "modal"}
    evidence = root / "combat.txt"
    if action == "save":
        with evidence.open("x", encoding="utf8") as out:
            out.write(execute(root, "combat"))
    contract["evidence"] = sha256(evidence.read_bytes()).hexdigest()
    if action == "save":
        with record.open("x", encoding="utf8") as out:
            out.write(json.dumps(contract, sort_keys=True))
    else:
        # Compare the exact canonical form, rejecting duplicate keys and malformed data.
        if record.read_bytes() != json.dumps(contract, sort_keys=True).encode():
            raise ValueError("Stale or altered contract")
        execute(root, "modal")  # Never execute command text supplied in a record.


def handoff(root):
    def child(action, reject=False):
        proc = subprocess.run([sys.executable, str(Path(__file__).resolve()), action],
                              cwd=root, text=True, capture_output=True, timeout=45)
        if reject:
            assert proc.returncode and "Stale or altered contract" in proc.stderr, proc.stderr
        else:
            assert not proc.returncode, proc.stderr
            print(proc.stdout, end="")

    before_sources = fingerprint(root)
    child("save")
    checkpoint = root / "checkpoint.json"
    saved = checkpoint.read_bytes()
    checkpoint.write_bytes(saved[:20])
    child("resume", reject=True)
    checkpoint.write_bytes(saved)
    for name in ("lab/modal.luau", "combat.txt", "checkpoint.json"):
        p = root / name
        before = p.read_bytes()
        if name.endswith(".json"):
            p.write_text(json.dumps({**json.loads(before), "next": "publish"}))
        else:
            p.write_bytes(before + b"\n")
        child("resume", reject=True)
        p.write_bytes(before)
    child("resume")
    assert before_sources == fingerprint(root) and checkpoint.read_bytes() == saved
    print("LAB-06 resumed in new process, rejected source drift, changed evidence and unsafe next task")


def main():
    action = sys.argv[1] if len(sys.argv)>1 else "all"
    if action == "studio":
        # Print for manual review. No editor, clipboard or network access.
        task = sys.argv[2] if len(sys.argv)==3 else ""
        if task not in TASKS:
            raise ValueError("Choose combat, horde, bots or modal")
        code = (ROOT / "lab" / (task+".luau")).read_text(encoding="utf8")
        def inline(match):
            source = (ROOT / (match[1]+".luau")).read_text(encoding="utf8")
            return "(function()\n"+source+"\nend)()"
        print('assert(game.PlaceId==0 and game.GameId==0 and workspace:FindFirstChild("Baseplate") and game:GetService("RunService"):IsEdit())')
        print(re.sub(r'require\("\.\./((?:modules|examples)/[A-Za-z]+)"\)', inline, code))
        return
    if action in ("save", "resume"):
        if not (Path.cwd() / ".synthetic-lab").is_file():
            raise ValueError("Expected isolated session")
        session(Path.cwd(), action)
        return
    with tempfile.TemporaryDirectory(prefix="odyssey-lab-") as tmp:
        root = Path(tmp)
        (root / ".synthetic-lab").touch()
        for folder, names in (("lab", TASKS), ("examples", ["Hit"]),
                              ("modules", json.loads((ROOT / "skills.json").read_bytes())["distribution"]["modules"])):
            (root / folder).mkdir()
            for name in names:
                if not name.isascii() or not name.isalpha():
                    raise ValueError("Invalid fixture name")
                path = Path(folder, name + ".luau")
                shutil.copyfile(ROOT / path, root / path)
        if action in ("all", "handoff"):
            handoff(root)
        if action=="all":
            for task in ("bots", "horde"):
                execute(root, task)
        elif action!="handoff":
            execute(root, action)


if __name__ == "__main__":
    main()
