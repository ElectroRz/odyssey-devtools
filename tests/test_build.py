from pathlib import Path
from xml.etree import ElementTree as ET
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import build

actual = build.OUT.read_bytes()
assert actual == build.render(), "Generated plugin differs from source"
root = ET.fromstring(actual)
model = root.find("Item")
assert model.attrib["class"] == "Model"
expected = {"Main": ("Script", "Main.server.lua"), "AuditCore": ("ModuleScript", "AuditCore.lua"),
            "StudioAdapter": ("ModuleScript", "StudioAdapter.lua")}
found = {}
for item in model.findall("Item"):
    props = item.find("Properties")
    name = props.find("string").text
    cls, source = expected[name]
    assert item.attrib["class"] == cls
    assert props.find("ProtectedString").text == (build.ROOT / "src" / source).read_text(encoding="utf-8")
    found[name] = True
assert set(found) == set(expected)
print("PASS deterministic build, XML structure, embedded source")
