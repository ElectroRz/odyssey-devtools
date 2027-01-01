"""Offline review of development archives with isolated install destinations."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]


def run(*args, cwd=ROOT, reject=False):
    env = {k: v for k, v in os.environ.items() if k.lower() != "psmodulepath"}
    proc = subprocess.run(args, cwd=cwd, env=env, capture_output=True, timeout=90)
    if reject:
        assert proc.returncode and reject in proc.stderr, proc.stderr
    else:
        assert not proc.returncode, proc.stderr
    return proc.stdout


def install(folder, target, kind, shell):
    target.mkdir()
    client = "codex" if kind=="full" else kind
    script = "./scripts/install.ps1" if kind=="full" else "./install.ps1"
    args = [shell, "-NoProfile", "-File", script, "-Project", str(target),
            "-Skill", "roblox-combat"]
    if kind=="full":
        args += ["-Agent", "Codex"]
    run(*args, "-WhatIf", cwd=folder)
    assert not list(target.iterdir())
    run(*args, "-Verify", cwd=folder, reject=b"Missing installation")
    run(*args, cwd=folder)
    assert b"PASS" in run(*args, "-Verify", cwd=folder)
    name = ".agents" if client=="codex" else ".claude"
    path = target / name / "skills/roblox-combat/SKILL.md"
    assert [p for p in target.rglob("*") if p.is_file()] == [path]
    path.write_bytes(b"custom")
    run(*args, "-WhatIf", cwd=folder, reject=b"Conflict")
    run(*args, cwd=folder, reject=b"Conflict")
    assert path.read_bytes() == b"custom"
    print("PASS", kind, shell, "isolated preview, verify, install and conflict")


with tempfile.TemporaryDirectory(prefix="odyssey-dist-") as tmp:
    root = Path(tmp)
    a, b = root / "first", root / "second"
    for destination in (a, b):
        run(sys.executable, "scripts/package.py", str(destination))
    run(sys.executable, "scripts/package.py", str(a), reject=b"FileExistsError")
    assert {p.name:p.read_bytes() for p in a.iterdir()} == {p.name:p.read_bytes() for p in b.iterdir()}
    manifest = json.loads((ROOT / "skills.json").read_bytes())
    sums = (a / "SHA256SUMS").read_text().splitlines()
    assert len(sums)==5
    labels = set()
    for line in sums:
        digest, filename = line.split()
        z = a / filename
        assert hashlib.sha256(z.read_bytes()).hexdigest()==digest
        with ZipFile(z) as archive:
            index = json.loads(archive.read("PACKAGE.json"))
            assert index["version"] == manifest["version"]+"-dev"
            kind = index["component"]
            labels.add(kind)
            assert sorted(archive.namelist()) == sorted([*index["files"],"PACKAGE.json"])
            for member, value in index["files"].items():
                assert re.fullmatch(r"[a-zA-Z0-9._/-]+",member) and ".." not in member and not member.startswith("/")
                assert hashlib.sha256(archive.read(member)).hexdigest()==value
            folder = root / kind
            archive.extractall(folder)
        assert (folder / "dist").exists() == (kind in ("full","studio"))
        assert (folder / "modules").exists() == (kind in ("full","luau"))
        assert len(list(folder.rglob("SKILL.md"))) == (len(manifest["skills"]) if kind in ("full","claude","codex") else 0)
        if kind=="luau":
            for sample in manifest["distribution"]["examples"]:
                run("lune", "run", f"examples/{sample}.luau", cwd=folder)
            sample = re.search(r"```luau\n(.*?)```", (folder / "START.md").read_text(encoding="utf8"), re.S)[1]
            (folder / "demo.luau").write_text(sample.replace("script.Parent.StateMachine", '"./modules/StateMachine"'))
            assert b"Done" in run("lune", "run", "demo.luau", cwd=folder)
        if kind in ("claude","codex","full"):
            for shell in ("pwsh","powershell.exe"):
                if shutil.which(shell):
                    install(folder, root / (kind+shell), kind, shell)
                else:
                    print("SKIP", shell)
    assert labels=={"claude","codex","full","studio","luau"}
    print("PASS five byte-identical archives, file checksums, isolation and Lune examples")
