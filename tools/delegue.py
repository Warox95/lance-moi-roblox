"""Délégué gratuit : confie un travail « gros en tokens » à une IA gratuite (fournisseurs gratuits d'OmniRoute) au lieu de Claude.

Pour : lire / résumer de gros fichiers ou logs, repérer où se trouve quelque chose, rédiger un premier jet
(texte, doc, test simple), comparer deux versions. Claude ne relit ensuite QUE la réponse, vite, et vérifie
les points importants dans le code (les IA gratuites se trompent souvent).

Exemples (depuis la racine du dépôt) :
    python tools\\delegue.py "Résume ce que fait ce fichier en 10 lignes" app/autopilot.py
    python tools\\delegue.py "Liste tous les boutons et leur id" app/templates/fiche.html
    git log -20 | python tools\\delegue.py "Résume ces commits" -
    python tools\\delegue.py "Premier jet d'un test pour X" tests/test_kit.py --long

Garde-fous : refuse .env, bases de données, fichiers du dossier de données AgentEtsy (données clients) ;
masque les secrets évidents. N'y passe jamais de données clients (noms, adresses, commandes).
"""
import argparse
import json
import os
import re
import sys
import time
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from free_review import load_env, redact  # noqa: E402

# Gratuits dans OmniRoute (jamais cc/ claude/ cx/ codex/ : ce sont les comptes payants).
LIBRES = ["gemini/gemini-3.5-flash-lite", "gemini/gemini-3.1-flash-lite", "gemini/gemini-flash-lite-latest", "auto/best-free"]

MAX_CHARS = 60_000
FORBIDDEN_SUFFIX = {".db", ".sqlite", ".sqlite3", ".pem", ".key", ".zip", ".png", ".jpg", ".jpeg", ".webp"}


def ask(base, key, model, user, timeout, system, max_tokens):
    body = json.dumps({"model": model, "temperature": 0.2, "max_tokens": max_tokens,
                       "messages": [{"role": "system", "content": system}, {"role": "user", "content": user}]}).encode()
    req = urllib.request.Request(base + "/chat/completions", data=body, headers={
        "Content-Type": "application/json", "Authorization": "Bearer " + key})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        data = json.load(r)
    text = (data.get("choices") or [{}])[0].get("message", {}).get("content") or ""
    text = re.sub(r"(?s)<think>.*?</think>", "", text).strip()
    if not text:
        raise RuntimeError("réponse vide")
    return data.get("model") or model, text


def refuse(path: Path) -> str:
    low = str(path).replace("\\", "/").lower()
    if path.name.startswith(".env") or path.suffix.lower() in FORBIDDEN_SUFFIX:
        return "fichier de secrets ou binaire"
    if "/agentetsy/" in low + "/" and "/agent_etsy/" not in low:
        return "dossier de données AgentEtsy (données clients)"
    return ""


def gather(sources):
    parts = []
    for src in sources:
        if src == "-":
            parts.append(("stdin", sys.stdin.read()))
            continue
        p = Path(src)
        why = refuse(p)
        if why:
            raise SystemExit(f"Refus : {src} ({why}).")
        parts.append((src, p.read_text(encoding="utf-8", errors="ignore")))
    text = "\n\n".join(f"===== {name} =====\n{body}" for name, body in parts)
    if len(text) > MAX_CHARS:
        text = text[:MAX_CHARS] + f"\n[… coupé à {MAX_CHARS} caractères]"
    return redact(text)


def main():
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except AttributeError:
            pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("tache", help="ce que l'IA gratuite doit faire")
    ap.add_argument("sources", nargs="*", help="fichiers à lui donner, '-' pour stdin")
    ap.add_argument("--long", action="store_true", help="réponse longue (premier jet), sinon 15 lignes max")
    ap.add_argument("--timeout", type=int, default=120)
    ap.add_argument("--omni", metavar="MODELE", help="passe par OmniRoute (comptes de l'utilisateur) avec ce modèle ; 'liste' affiche les modèles")
    a = ap.parse_args()
    load_env()
    base = os.environ.get("OMNIROUTE_BASE_URL", "http://127.0.0.1:20128/v1").rstrip("/")
    key = os.environ.get("OMNIROUTE_API_KEY", "")
    if not key:
        print("[délégué] OMNIROUTE_API_KEY absente du .env : fais le travail toi-même.")
        return 0
    if a.omni:
        if a.omni == "liste":
            req = urllib.request.Request(base + "/models", headers={"Authorization": "Bearer " + key})
            with urllib.request.urlopen(req, timeout=30) as r:
                print("\n".join(m["id"] for m in json.load(r).get("data", [])))
            return 0
    content = gather(a.sources) if a.sources else ""
    system = ("Tu es un assistant de développement précis (projet de jeux Roblox en Luau). "
              "Réponds en français. N'invente rien : si l'info n'est pas dans le texte fourni, dis « pas trouvé ». "
              "Cite fichier:ligne ou les noms exacts quand c'est utile. "
              + ("Réponse complète attendue." if a.long else "Réponse courte : 15 lignes max."))
    user = a.tache + ("\n\n" + content if content else "")
    # Répartit entre fournisseurs (un modèle de chaque famille à tour de rôle), et en cas de saturation (429)
    # attend puis refait un tour : on insiste avant de rendre la main à Claude.
    order = [a.omni] if a.omni else LIBRES  # fournisseurs gratuits d'OmniRoute, on descend seulement si saturé
    errors = []
    for wait in (0, 15, 40):
        if wait:
            time.sleep(wait)
        for m in order:
            try:
                model, text = ask(base, key, m, user, a.timeout, system=system, max_tokens=(32000 if a.omni else 8000) if a.long else 900)
                if re.search(r"\b(We need|Let's think|we must)\b", text[:400]):
                    raise RuntimeError("raisonnement affiché")
                print(f"[délégué : {model}]\n{text}")
                return 0
            except Exception as e:  # noqa: BLE001 - on essaie le modèle suivant
                errors.append(f"{m}: {e}")
    print("[délégué] aucune IA gratuite n'a répondu après 3 tours (" + " | ".join(errors[-2:]) + ") : fais le travail toi-même.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
