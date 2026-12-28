"""Exercise validation on disposable copies, including refusal before sync."""
import shutil
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

repo = Path(__file__).resolve().parents[1]
with TemporaryDirectory() as tmp:
    root = Path(tmp)
    script = root / "scripts/skills.py"
    script.parent.mkdir()
    shutil.copy(repo / "scripts/skills.py", script)
    shutil.copy(repo / "skills.json", root)
    shutil.copytree(repo / ".agents/skills", root / ".agents/skills")

    def run(*args, error=None):
        proc = subprocess.run([sys.executable, script, *args], capture_output=True, text=True)
        if error:
            assert proc.returncode and error in proc.stderr, proc.stderr
        else:
            assert proc.returncode == 0, proc.stderr

    run("--sync")
    first = {p: p.read_bytes() for p in root.glob(".claude/skills/**/*.md")}
    run("--sync")
    assert first and all(p.read_bytes() == data for p, data in first.items())
    source = root / ".agents/skills/roblox-blender/SKILL.md"
    original = source.read_bytes()
    for old, new, reason in [(b"name:", b"wrong:", "invalid header"),
                             (b"references/pipeline.md", b"../external", "unsafe reference")]:
        source.write_bytes(original.replace(old, new))
        run("--sync", error=reason)
        assert all(p.read_bytes() == data for p, data in first.items())
    source.write_bytes(original)
    ref = root / ".claude/skills/roblox-blender/references/pipeline.md"
    ref.write_bytes(b"drift")
    run(error="Mirror mismatch")
    run("--sync")
    assert ref.read_bytes() == first[ref]
    (root / ".agents/skills/roblox-blender/references/pipeline.md").unlink()
    run("--sync", error="missing paths")
    print("PASS repeatable sync, malformed header, unsafe link, mirror repair and missing file")
