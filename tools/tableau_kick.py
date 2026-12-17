"""Génère docs/jeux/kick-a-ball/TABLEAU.html (une page) à partir de etat.txt, fusions.txt et git.
Lecture seule : ne lance rien d'autre que `git branch`. Usage : python tools/tableau_kick.py"""
import re
import subprocess
from datetime import datetime
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT / "KickABall"
LOGS = REPO / "outils" / "logs"
OUT = ROOT / "docs" / "jeux" / "kick-a-ball" / "TABLEAU.html"
WHO = {
    "claude2": "Claude n°2 (Opus, OmniRoute)",
    "codex": "Codex (2e compte)",
    "codex n°1": "Codex n°1",
    "chef": "Pilote (Claude principal)",
}


def git(*a):
    try:
        r = subprocess.run(["git", *a], cwd=REPO, capture_output=True, text=True, timeout=30)
        return r.stdout
    except Exception:
        return ""


def lines(p):
    try:
        return p.read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError:
        return []


merged = {b.strip("* +") for b in git("branch", "--merged", "integ-refs").splitlines()}
all_branches = {b.strip("* +") for b in git("branch").splitlines()}
hashes = {}
for l in lines(LOGS / "fusions.txt"):
    m = re.search(r"✓ (\S+) fusionné et poussé (\w+)", l)
    if m:
        hashes[m.group(1)] = (l.split()[0], m.group(2))
conflits = {m.group(1) for l in lines(LOGS / "fusions.txt") if (m := re.search(r"✗ (\S+) conflit", l))}

tasks = {}
for l in lines(LOGS / "etat.txt"):
    p = [x.strip() for x in l.split("·")]
    if len(p) < 4 or " sur " not in p[2]:
        continue
    tid, br = p[2].split(" sur ", 1)
    tasks[tid.strip()] = (p[0], p[1], br.strip(), p[3])

rows = []
for tid, (when, who, br, res) in tasks.items():
    ok = res.startswith("contrôles OK")
    if br in merged and ok:
        st, cls = "Fusionné", "ok"
        h = hashes.get(br)
        proof = f"git : branche dans integ-refs" + (f" · fusion {h[1]} à {h[0]}" if h else "") + f" · contrôles auto OK ({when})"
    elif br in conflits and ok:
        st, cls = "Bloqué (conflit)", "ko"
        proof = "fusion_auto a signalé un conflit ; pas fusionné d'après git"
    elif ok:
        st, cls = "Terminé, pas fusionné", "wait"
        proof = f"contrôles auto OK ({when}) mais branche absente de integ-refs"
    else:
        st, cls = "Échec", "ko"
        proof = f"{res} ({when})"
    rows.append((when, tid, WHO.get(who, who), br, st, cls, proof))
rows.sort(reverse=True)

ia = sorted((LOGS.parent.parent.parent / "docs" / "jeux" / "kick-a-ball" / "ia_gratuites").glob("*.md"),
            key=lambda p: p.stat().st_mtime, reverse=True)
ia = ia or sorted((ROOT / "docs" / "jeux" / "kick-a-ball" / "ia_gratuites").glob("*"), reverse=True)

n = lambda c: sum(1 for r in rows if r[5] == c)
body = []
for when, tid, who, br, st, cls, proof in rows:
    body.append(f"<tr class={cls}><td>{escape(tid)}</td><td>{escape(who)}</td><td>{escape(br)}</td>"
                f"<td><b>{st}</b></td><td>{escape(proof)}</td></tr>")

orphan = sorted(b for b in all_branches - merged - {"integ-refs"} if b not in {r[3] for r in rows if r[5] != "ok"})
html = f"""<!doctype html><meta charset=utf-8><title>Kick a Ball – tableau</title>
<style>body{{font:14px system-ui;margin:20px;background:#111;color:#eee}}table{{border-collapse:collapse;width:100%}}
td,th{{border-bottom:1px solid #333;padding:5px 8px;text-align:left}}.ok td:nth-child(4){{color:#6f6}}.ko td:nth-child(4){{color:#f66}}
.wait td:nth-child(4){{color:#fc4}}.box{{background:#222;padding:10px;margin:12px 0;border-left:4px solid #fc4}}h1,h2{{margin:.4em 0}}</style>
<h1>Kick a Ball – tableau de bord</h1>
<p>Généré le {datetime.now():%d/%m %H:%M} · branche <b>integ-refs</b> · {n('ok')} fusionnées · {n('wait')} terminées non fusionnées · {n('ko')} bloquées/échecs</p>
<div class=box><b>⚠ Non vérifié :</b> aucune tâche n'a été testée en jeu (Play) par un humain, seulement les contrôles automatiques
(selene/stylua/build). « Fusionné » = confirmé par git. « Qui » vient du journal etat.txt : « codex » ne dit pas quel compte.
Je ne vois pas les processus en cours sur le PC : « en cours » n'est pas affiché ici, regarde les 2 fenêtres Claude.
ETAT.md date de 12:35 : périmé.</div>
<h2>Tâches (plus récentes d'abord)</h2>
<table><tr><th>Tâche<th>Qui<th>Branche<th>État<th>Preuve</tr>{''.join(body)}</table>
<h2>Branches non fusionnées sans entrée au journal</h2><p>{escape(', '.join(orphan)) or 'aucune'}</p>
<h2>IA gratuites (travaux livrés, fichiers)</h2><ul>{''.join(f'<li>{escape(p.name)}</li>' for p in ia[:12])}</ul>
<h2>À faire / en attente (d'après ETAT.md, non vérifié)</h2><ul>
<li>Sons : 50 mp3 importés par toi, puis remplir les ids (tools/sons_ids.py)</li>
<li>Croquis ballons : attendent ta validation avant Blender</li>
<li>Clé ElevenLabs à régénérer (dans .env)</li></ul>"""
OUT.write_text(html, encoding="utf-8")
print(OUT)
import os, sys
if os.name == 'nt' and '--no-open' not in sys.argv:
    os.startfile(OUT)
