"""Check the distribution, or refresh tracked Claude copies from Codex sources."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / ".agents/skills"
MIRROR = ROOT / ".claude/skills"

def unique_keys(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("Duplicate manifest key")
    return dict(pairs)


def load_manifest():
    doc = json.loads((ROOT / "skills.json").read_bytes(), object_pairs_hook=unique_keys)
    if not re.fullmatch(r"\d+\.\d+\.\d+", doc["version"]) or not doc["skills"]:
        raise ValueError("Missing version or empty manifest")
    for name, files in doc["skills"].items():
        if (not re.fullmatch(r"roblox-[a-z0-9]+(?:-[a-z0-9]+)*", name)
                or files != sorted(set(files)) or "SKILL.md" not in files
                or any(f != "SKILL.md" and not re.fullmatch(
                    r"references/[a-z0-9-]+\.md", f) for f in files)):
            raise ValueError(f"Invalid manifest entry: {name}")
    return doc["skills"]


def check_tree(root, files, missing_ok=False):
    expected = set(files) | {d for p in files for d in p.parents if d != Path(".")}
    if root.is_symlink() or root.parent.is_symlink():
        raise ValueError(f"Linked root: {root}")
    actual = set()
    for path in root.rglob("*"):
        relative = path.relative_to(root)
        if (path.is_symlink() or getattr(path.lstat(), "st_file_attributes", 0) & 1024
                or path.is_file() != (relative in files)):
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
    manifest = load_manifest()
    files = {Path(n, f) for n, entries in manifest.items() for f in entries}
    check_tree(SOURCE, files)
    check_tree(MIRROR, files, sync)
    contents = {p: (SOURCE / p).read_bytes() for p in sorted(files)}
    if len({validate(n, contents[Path(n, "SKILL.md")]) for n in manifest}) != len(manifest):
        raise ValueError("Duplicate trigger descriptions")
    for p, raw in contents.items():
        body = raw.decode("utf-8")
        if not body.strip():
            raise ValueError(f"Empty file: {p}")
        links = re.findall(r"\]\(([^)]+)\)", body)
        for link in links:
            if not link.startswith("https://") and link not in manifest[p.parts[0]]:
                raise ValueError(f"Broken or unsafe reference in {p}: {link}")
        if p.name == "SKILL.md" and set(manifest[p.parent.name]) - {"SKILL.md", *links}:
            raise ValueError(f"Unlinked reference: {p}")
    for name, data in contents.items():
        dest = MIRROR / name
        if sync and (not dest.exists() or dest.read_bytes() != data):
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
        if dest.read_bytes() != data:
            raise ValueError(f"Mirror mismatch: {dest}")
    print(f"PASS {len(manifest)} skills, {len(contents)} files and byte-identical mirrors")


if __name__ == "__main__":
    main()
