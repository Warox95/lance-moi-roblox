#!/usr/bin/env python3
"""Génère les sons de Kick a Ball avec l'API ElevenLabs Sound Effects.

Lit docs/jeux/kick-a-ball/sons/LISTE.md (tableau : `nom` | moment | durée | prompt anglais).
La clé vient de l'environnement ou du .env (ELEVENLABS_API_KEY) ; elle n'est jamais affichée ni écrite.
Par défaut : simulation (rien n'est envoyé, rien n'est dépensé). Avec --go : génère les .mp3 manquants
dans KickABall/audio/. Usage : python tools/sfx_elevenlabs.py [--go] [--only nom1,nom2]
"""
import argparse, json, os, re, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LISTE = ROOT / "docs/jeux/kick-a-ball/sons/LISTE.md"
OUT = ROOT / "KickABall/audio"
URL = "https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128"


def load_key():
    key = os.environ.get("ELEVENLABS_API_KEY", "")
    env = ROOT / ".env"
    if not key and env.is_file():
        for line in env.read_text(encoding="utf-8", errors="ignore").splitlines():
            if line.startswith("ELEVENLABS_API_KEY="):
                key = line.split("=", 1)[1].strip().strip('"').strip("'")
    return key


def rows():
    for line in LISTE.read_text(encoding="utf-8").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 4 or not re.match(r"^`?[a-z0-9_]+`?$", cells[0]):
            continue
        try:
            dur = float(cells[2].replace(",", ".").split()[0])
        except ValueError:
            continue
        yield cells[0].strip("`"), min(max(dur, 0.5), 22.0), cells[3]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--go", action="store_true", help="génère vraiment (consomme des crédits ElevenLabs)")
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    only = {x for x in a.only.split(",") if x}
    todo = [r for r in rows() if (not only or r[0] in only) and not (OUT / f"{r[0]}.mp3").exists()]
    print(f"{len(todo)} son(s) à produire ; sortie : {OUT}")
    if not a.go:
        for n, d, p in todo:
            print(f"  {n}  {d:g}s  {p[:70]}")
        print("Simulation : rien envoyé. Relance avec --go quand la clé est dans .env.")
        return 0
    key = load_key()
    if not key:
        print("ELEVENLABS_API_KEY absente (variable d'environnement ou .env) : arrêt.")
        return 1
    OUT.mkdir(parents=True, exist_ok=True)
    for n, d, p in todo:
        body = json.dumps({"text": p, "duration_seconds": d, "prompt_influence": 0.5}).encode()
        req = urllib.request.Request(URL, data=body, headers={"xi-api-key": key, "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                (OUT / f"{n}.mp3").write_bytes(r.read())
            print(f"ok {n}")
        except Exception as e:  # noqa: BLE001
            print(f"échec {n} : {type(e).__name__} {getattr(e, 'code', '')}")
        time.sleep(1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
