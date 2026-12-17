#!/usr/bin/env python3
"""Remplit les ids des meshes de ballons dans KickABall/src/shared/Config/BallMeshes.luau.
Usage : python tools/meshes_ids.py correspondance.json   (JSON : {"01_commun": "rbxassetid://123", ...} ou {"01_commun": 123})
"""
import json, re, sys
from pathlib import Path

CFG = Path(__file__).resolve().parent.parent / "KickABall/src/shared/Config/BallMeshes.luau"
ids = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
src = CFG.read_text(encoding="utf-8")
done = 0
for name, value in ids.items():
    value = str(value)
    if not value.startswith("rbxassetid://"):
        value = "rbxassetid://" + re.sub(r"\D", "", value)
    src, n = re.subn(rf'(\["{re.escape(name)}"\] = \{{ id = )"[^"]*"', rf'\1"{value}"', src)
    if n == 0:
        print(f"inconnu : {name}")
    done += n
CFG.write_text(src, encoding="utf-8")
print(f"{done} mesh(es) renseigné(s) sur {len(ids)}")
