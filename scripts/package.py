"""Build local development archives from reviewed paths only. Never publish."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import re
import stat
import subprocess
import sys
from zipfile import ZipFile, ZipInfo

import build
import skills

ROOT = skills.ROOT


def read(name):
    path = ROOT
    for segment in name.split("/"):
        if not re.fullmatch(r"[.a-zA-Z0-9_-]+", segment) or segment in (".", ".."):
            raise ValueError("Unsafe package path")
        path /= segment
        if path.is_symlink() or getattr(path.lstat(), "st_file_attributes", 0) & 1024:
            raise ValueError("Linked package input")
    if not stat.S_ISREG(path.stat().st_mode):
        raise ValueError("Expected a regular file")
    return path.read_bytes()


def archive(files):
    out = io.BytesIO()
    with ZipFile(out, "w") as z:
        for name, content in sorted(files.items()):
            entry = ZipInfo(name, (1980, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            z.writestr(entry, content)
    return out.getvalue()


def components():
    subprocess.run([sys.executable, str(ROOT / "scripts/skills.py")], check=True)
    manifest = json.loads(read("skills.json"), object_pairs_hook=skills.unique_keys)
    spec = manifest["distribution"]
    if manifest["channel"] != "dev" or spec["plugin"] != "dist/OdysseyDevTools.rbxmx":
        raise ValueError("Expected development manifest and supported plugin")
    for key in ("modules", "examples"):
        names = spec[key]
        if not names or len(names) != len(set(names)) or not all(
                re.fullmatch("[a-zA-Z][a-zA-Z0-9]*", n) for n in names):
            raise ValueError("Invalid distribution list")
    if set(spec["modules"]) != {p.stem for p in (ROOT / "modules").glob("*.luau")}:
        raise ValueError("Module manifest mismatch")
    sources = [f".agents/skills/{n}/{f}" for n, group in manifest["skills"].items() for f in group]
    agent = {p: read(p) for p in [*sources, "skills.json", "scripts/install.ps1"]}
    modules = {p: read(p) for p in ["modules/README.md", "modules/ADVANCED.md",
               *[f"modules/{n}.luau" for n in spec["modules"]],
               *[f"examples/{n}.luau" for n in spec["examples"]],
               "tests/foundations.luau", "tests/advanced.luau"]}
    plugin = {spec["plugin"]: read(spec["plugin"])}
    if plugin[spec["plugin"]] != build.render():
        raise ValueError("Rebuild plugin from reviewed sources")
    version = manifest["version"] + "-dev"
    common = {"LICENSE": read("LICENSE"), "START.md": read("docs/START.md")}
    packages = {"full": {**agent, **modules, **plugin}, "luau": modules, "studio": plugin}
    for client in ("Claude", "Codex"):
        # Keep the original installer and its canonical input nested outside client discovery.
        wrapper = """#requires -Version 5.1
[CmdletBinding(DefaultParameterSetName='Project', SupportsShouldProcess)]
param(
    [Parameter(ParameterSetName='Project', Mandatory)][string]$Project,
    [Parameter(ParameterSetName='Global', Mandatory)][switch]$Global,
    [string[]]$Skill, [switch]$Verify
)
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/payload/scripts/install.ps1" -Agent CLIENT @PSBoundParameters
"""
        packages[client.lower()] = {"install.ps1": wrapper.replace("CLIENT", client).encode(),
                                    **{"payload/" + k: v for k, v in agent.items()}}
    for label, files in packages.items():
        index = {"version": version, "component": label,
                 "files": {k: hashlib.sha256(v).hexdigest() for k, v in {**files, **common}.items()}}
        info = (json.dumps(index, sort_keys=True, indent=2) + "\n").encode()
        yield f"odyssey-{version}-{label}.zip", archive({**common, **files, "PACKAGE.json": info})


def pack(destination):
    files = dict(components())
    destination.mkdir(exist_ok=False)
    checks = []
    for name, content in sorted(files.items()):
        with (destination / name).open("xb") as out:
            out.write(content)
        checks.append(f"{hashlib.sha256(content).hexdigest()}  {name}\n")
    with (destination / "SHA256SUMS").open("xb") as out:
        out.write("".join(checks).encode())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="New directory, never an existing installation")
    pack(parser.parse_args().destination)
