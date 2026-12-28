"""Check the distribution, or refresh tracked Claude copies from Codex sources."""
import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / ".agents/skills"
MIRROR = ROOT / ".claude/skills"
NAMES = sorted("roblox-" + suffix for suffix in """
architect luau security performance studio-mcp rojo ui-ux world-builder animation
data economy testing game-design liveops release
""".split())


def check_tree(root, missing_ok=False):
    expected = {p for name in NAMES for p in (name, name + "/SKILL.md")}
    if root.is_symlink() or root.parent.is_symlink():
        raise ValueError(f"Linked root: {root}")
    actual = set()
    for path in root.rglob("*"):
        relative = path.relative_to(root).as_posix()
        if path.is_symlink() or path.is_file() != relative.endswith("/SKILL.md"):
            raise ValueError(f"Unexpected entry: {path}")
        actual.add(relative)
    if actual - expected or (not missing_ok and expected - actual):
        raise ValueError(f"Unexpected or missing paths in {root}: {sorted(actual ^ expected)}")


def validate(name, raw):
    # Deliberately narrow YAML subset shared by both clients.
    text = raw.decode("utf-8")
    match = re.fullmatch(
        r'---\nname: ([a-z0-9-]+)\ndescription: "([^"\\\x00-\x1f]{40,1024})"\n---\n(.+)',
        text, re.S)
    if not match or match[1] != name or "\r" in text:
        raise ValueError(f"{name}: invalid header, name or line endings")
    body = match[3]
    sections = re.split(r"^## (.+)\n", body, flags=re.M)
    if (sections[1::2] != ["Procedure", "Pitfalls", "Acceptance"]
            or any(len(s.strip()) < 60 for s in sections[2::2])
            or re.findall(r"^(\d+)\. ", sections[2], re.M) != ["1", "2", "3"]
            or not re.search(r"\[Official reference\]\(https://(?:create\.roblox\.com|luau\.org|rojo\.space)/[^ )]+\)", body)
            or re.search(r"\b(TODO|TBD|FIXME)\b", body)):
        raise ValueError(f"{name}: incomplete workflow or reference")
    return match[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sync", action="store_true", help="replace generated Claude copies")
    sync = parser.parse_args().sync
    check_tree(SOURCE)
    check_tree(MIRROR, sync)
    contents = {n: (SOURCE / n / "SKILL.md").read_bytes() for n in NAMES}
    if len({validate(n, data) for n, data in contents.items()}) != len(NAMES):
        raise ValueError("Duplicate trigger descriptions")
    for name, data in contents.items():
        dest = MIRROR / name / "SKILL.md"
        if sync and (not dest.exists() or dest.read_bytes() != data):
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
        if dest.read_bytes() != data:
            raise ValueError(f"Mirror mismatch: {dest}")
    print(f"PASS {len(contents)} skills and byte-identical mirrors")


if __name__ == "__main__":
    main()
