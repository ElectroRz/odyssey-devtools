#!/usr/bin/env python3
"""Build the Roblox XML plugin model from source without external dependencies."""
from pathlib import Path
from xml.etree import ElementTree as ET
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "dist" / "OdysseyDevTools.rbxmx"

def item(parent, cls, name, ref, source=None):
    node = ET.SubElement(parent, "Item", {"class": cls, "referent": ref})
    props = ET.SubElement(node, "Properties")
    ET.SubElement(props, "string", {"name": "Name"}).text = name
    if source is not None:
        ET.SubElement(props, "ProtectedString", {"name": "Source"}).text = source
    return node

def render():
    root = ET.Element("roblox", {"version": "4", "xmlns:xmime": "http://www.w3.org/2005/05/xmlmime",
                                  "xmlns:xsi": "http://www.w3.org/2001/XMLSchema-instance"})
    ET.SubElement(root, "External").text = "null"
    ET.SubElement(root, "External").text = "nil"
    model = item(root, "Model", "OdysseyDevTools", "RBX0")
    for ref, cls, name, filename in [
        ("RBX1", "Script", "Main", "Main.server.lua"),
        ("RBX2", "ModuleScript", "AuditCore", "AuditCore.lua"),
        ("RBX3", "ModuleScript", "StudioAdapter", "StudioAdapter.lua"),
    ]:
        item(model, cls, name, ref, (ROOT / "src" / filename).read_text(encoding="utf-8"))
    return ET.tostring(root, encoding="utf-8", xml_declaration=True) + b"\n"

if __name__ == "__main__":
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(render())
    print(f"Built {OUT.relative_to(ROOT)} ({OUT.stat().st_size} bytes)")
