"""Récupère le classement public Roblox du jour (Top Playing Now, Trending, Up-and-Coming...) avec visites,
date de création et genre. Écrit docs/recherche/brut/classements_roblox_AAAA-MM-JJ.md. Sans clé, sans compte."""
import datetime, json, os, urllib.request
out = os.path.join(os.path.dirname(__file__), "..", "docs", "recherche", "brut")
os.makedirs(out, exist_ok=True)
get = lambda u: json.load(urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": "Mozilla/5.0"}), timeout=25))
d = get("https://apis.roblox.com/explore-api/v1/get-sorts?sessionId=veille&device=computer&country=all")
rows, lines = {}, []
for s in d.get("sorts", []):
    g = s.get("games") or []
    if not g:
        continue
    lines.append(f"\n## {s.get('sortId')} ({s.get('sortDisplayName')})")
    for x in g[:25]:
        rows[x.get("universeId")] = x
        lines.append(f"- {x.get('name')} | joueurs {x.get('playerCount')} | upvotes {x.get('totalUpVotes')} down {x.get('totalDownVotes')} | univers {x.get('universeId')}")
ids, det = list(rows), {}
for i in range(0, len(ids), 50):
    for g in get("https://games.roblox.com/v1/games?universeIds=" + ",".join(map(str, ids[i:i + 50])))["data"]:
        det[g["id"]] = g
lines.append("\n## Détails (création, visites, genre, description courte)")
for g in sorted(det.values(), key=lambda g: -(g.get("playing") or 0)):
    desc = (g.get("description") or "")[:160].replace("\n", " ")
    lines.append(f"- {g['name']} | en jeu {g.get('playing')} | visites {g.get('visits')} | créé {g.get('created','')[:10]} | maj {g.get('updated','')[:10]} | genre {g.get('genre')}/{g.get('genre_l1')}/{g.get('genre_l2')} | {desc}")
day = datetime.date.today().isoformat()
path = os.path.join(out, f"classements_roblox_{day}.md")
open(path, "w", encoding="utf-8").write(f"# Classements Roblox (API explore, {day})\n" + "\n".join(lines))
print(path, len(det), "jeux")
