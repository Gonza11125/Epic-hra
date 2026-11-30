#!/usr/bin/env python3
"""
Sestaví MegaCoinSimulator.rbxlx ze složky src/ (bez Rojo, bez instalace).
Spuštění:  python3 build.py
Výsledek otevři v Roblox Studiu (File > Open from File).

Konvence (stejná jako Rojo):
  Neco.server.lua -> Script
  Neco.client.lua -> LocalScript
  Neco.lua        -> ModuleScript
  složka          -> Folder
"""
import os
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "MegaCoinSimulator.rbxlx")

SERVICES = {"ReplicatedStorage", "ServerScriptService", "StarterPlayer"}
SPECIAL_FOLDERS = {"StarterPlayerScripts": "StarterPlayerScripts", "StarterCharacterScripts": "StarterCharacterScripts"}

_ref = [0]


def ref():
    _ref[0] += 1
    return "RBX%08X" % _ref[0]


def cdata(text):
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(cls, name, children="", source=None, extra=""):
    props = '<string name="Name">%s</string>' % escape(name)
    if source is not None:
        props += '<ProtectedString name="Source">%s</ProtectedString>' % cdata(source)
    props += extra
    return '<Item class="%s" referent="%s"><Properties>%s</Properties>%s</Item>\n' % (cls, ref(), props, children)


def build_dir(path, cls=None):
    name = os.path.basename(path)
    children = ""
    for entry in sorted(os.listdir(path)):
        full = os.path.join(path, entry)
        if os.path.isdir(full):
            children += build_dir(full)
        elif entry.endswith(".lua"):
            with open(full, encoding="utf-8") as f:
                src = f.read()
            if entry.endswith(".server.lua"):
                children += item("Script", entry[:-len(".server.lua")], source=src)
            elif entry.endswith(".client.lua"):
                children += item("LocalScript", entry[:-len(".client.lua")], source=src)
            else:
                children += item("ModuleScript", entry[:-len(".lua")], source=src)
    return item(cls or SPECIAL_FOLDERS.get(name, "Folder"), name, children)


def main():
    body = ""
    for service in sorted(os.listdir(SRC)):
        full = os.path.join(SRC, service)
        if os.path.isdir(full):
            if service not in SERVICES:
                raise SystemExit("Neznámá služba: " + service)
            body += build_dir(full, cls=service)
    # Future lighting = nejhezčí stíny a světla
    body += item("Lighting", "Lighting", extra='<token name="Technology">4</token>')
    xml = '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" version="4">\n' + body + "</roblox>\n"
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(xml)
    print("Hotovo:", OUT, "(%d kB)" % (len(xml.encode("utf-8")) // 1024))


if __name__ == "__main__":
    main()
