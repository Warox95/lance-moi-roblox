#!/usr/bin/env python3
"""Remplit les ids d'assets dans KickABall/src/shared/Config/Sounds.luau.
Usage : python tools/sons_ids.py correspondance.json   (JSON : {"ui_click": "rbxassetid://123", ...} ou {"ui_click": 123})
"""
import json, re, sys
from pathlib import Path

CFG = Path(__file__).resolve().parent.parent / "KickABall/src/shared/Config/Sounds.luau"
ids = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
src = CFG.read_text(encoding="utf-8")
done = 0
for name, value in ids.items():
    value = str(value)
    if not value.startswith("rbxassetid://"):
        value = "rbxassetid://" + re.sub(r"\D", "", value)
    src, n = re.subn(rf'(\b{re.escape(name)} = \{{ id = )"[^"]*"', rf'\1"{value}"', src)
    done += n
CFG.write_text(src, encoding="utf-8")
print(f"{done} son(s) renseigné(s) sur {len(ids)}")
