"""Avis gratuits : relecture d'un diff par 2-3 modèles gratuits via FreeLLMAPI (local).

Usage :
    python tools/free_review.py            # git diff + git diff --staged
    python tools/free_review.py fichier.diff
    git diff main | python tools/free_review.py -
    python tools/free_review.py --soft     # ne fait jamais échouer le workflow (exit 0)
Options : --models m1,m2,m3  --n 3  --timeout 90

Config : FREELLMAPI_BASE_URL et FREELLMAPI_API_KEY (variables d'env ou .env à la racine du dépôt).
Stdlib uniquement. N'envoie jamais .env ; masque les secrets évidents.
"""
import argparse
import concurrent.futures as cf
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

# Modèles gratuits classés du meilleur au moins bon : on prend toujours le premier dispo,
# on ne descend que s'il est saturé (429/503). Les alias "claude-*" de FreeLLMAPI sont exclus :
# ils renvoient en réalité vers qwen3.8-27b.
BEST = [
    "deepseek-v4-pro", "qwen3.8-max", "kimi-k3-nvidia-direct", "glm-5.3", "gpt-5.6-luna",
    "qwen3.7-max", "gemini-3.8-flash", "qwen3.5-397b", "mistral-large-4", "nemotron-3-ultra-550b",
    "deepseek-v4-flash", "minimax-m3", "gpt-oss-120b", "llama-3.3-70b", "qwen3.8-27b",
]
# Relecture : 3 avis de familles différentes, chacun commence par son meilleur modèle.
SLOTS = [
    ["deepseek-v4-pro", "qwen3.8-max", "qwen3.7-max", "deepseek-v4-flash", "mistral-large-4"],
    ["kimi-k3-nvidia-direct", "gpt-5.6-luna", "gemini-3.8-flash", "gpt-oss-120b", "llama-3.3-70b"],
    ["glm-5.3", "qwen3.5-397b", "nemotron-3-ultra-550b", "minimax-m3", "qwen3.8-27b"],
]
MAX_CHARS = 60_000
PROMPT = (
    "Tu es un relecteur de code exigeant. Relis ce diff (projet de jeux Roblox en Luau). "
    "Réponds en français, de façon concise (15 lignes max), en 3 rubriques : "
    "1) Bugs probables, 2) Risques (sécurité, données perso, actions réelles non validées, régressions), "
    "3) Suggestions. Cite fichier:ligne quand possible. Si rien de notable, dis-le en une ligne."
)
SECRET_PATTERNS = [
    re.compile(r"(?i)\b(freellmapi-|sk-|gsk_|ghp_|github_pat_|xox[bap]-|AKIA)[A-Za-z0-9_\-]{8,}"),
    re.compile(r"(?i)((?:api[_-]?key|secret|token|password|passwd|authorization)\s*[\"']?\s*[:=]\s*[\"']?)([^\s\"',]{6,})"),
]


def repo_root():
    try:
        out = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, encoding="utf-8")
        return Path(out.stdout.strip()) if out.returncode == 0 else Path.cwd()
    except OSError:
        return Path.cwd()


def load_env():
    root = repo_root()
    candidates = [root / ".env"]
    try:  # dans un worktree git, le .env est dans le dépôt principal
        common = subprocess.run(["git", "rev-parse", "--git-common-dir"], capture_output=True, text=True, cwd=root).stdout.strip()
        if common:
            candidates.append((root / common).resolve().parent / ".env")
    except OSError:
        pass
    for p in candidates:
        if p.is_file():
            for line in p.read_text(encoding="utf-8", errors="ignore").splitlines():
                if "=" in line and not line.lstrip().startswith("#"):
                    k, v = line.split("=", 1)
                    os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))
            break
    return os.environ.get("FREELLMAPI_BASE_URL", "http://127.0.0.1:31415/v1").rstrip("/"), os.environ.get("FREELLMAPI_API_KEY", "")


def drop_env_files(diff):
    """Retire du diff les blocs concernant .env / fichiers de secrets."""
    blocks = re.split(r"(?m)^(?=diff --git )", diff)
    bad = re.compile(r"(^|/)(\.env(\.[\w.-]+)?|secrets?\.[\w]+|.*\.pem|.*\.key)( |$)")
    keep = []
    for b in blocks:
        head = b.splitlines()[0] if b else ""
        if head.startswith("diff --git ") and any(bad.search(part[2:] if part[:2] in ("a/", "b/") else part) for part in head.split()[2:4]):
            continue
        keep.append(b)
    return "".join(keep)


def redact(text):
    text = SECRET_PATTERNS[0].sub(lambda m: m.group(1) + "***", text)
    return SECRET_PATTERNS[1].sub(lambda m: m.group(1) + "***", text)


def get_diff(src):
    if src == "-":
        return sys.stdin.read()
    if src:
        if Path(src).name.startswith(".env"):
            raise SystemExit("Refus : on n'envoie jamais un fichier .env.")
        return Path(src).read_text(encoding="utf-8", errors="ignore")
    parts = []
    for args in (["git", "diff"], ["git", "diff", "--staged"]):
        r = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="ignore")
        parts.append(r.stdout)
    return "\n".join(p for p in parts if p.strip())


def ask(base, key, model, diff, timeout):
    body = json.dumps({
        "model": model,
        "messages": [{"role": "system", "content": PROMPT}, {"role": "user", "content": "```diff\n" + diff + "\n```"}],
        "temperature": 0.2,
        "max_tokens": 900,
    }).encode()
    req = urllib.request.Request(base + "/chat/completions", data=body, headers={
        "Content-Type": "application/json", "Authorization": "Bearer " + key})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        data = json.load(r)
    text = (data.get("choices") or [{}])[0].get("message", {}).get("content") or ""
    text = re.sub(r"(?s)<think>.*?</think>", "", text)
    if not text.strip():
        raise RuntimeError("réponse vide")
    return data.get("model") or model, text.strip()


def run_slot(base, key, candidates, diff, timeout):
    errors = []
    for m in candidates + ["auto"]:
        try:
            return ask(base, key, m, diff, timeout)
        except Exception as e:  # noqa: BLE001 - on veut tout attraper, c'est un avis facultatif
            errors.append(f"{m}: {getattr(e, 'code', '')} {e}".strip())
    raise RuntimeError(" | ".join(errors[-3:]))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("source", nargs="?", help="fichier diff, '-' pour stdin (défaut : git diff)")
    ap.add_argument("--soft", action="store_true", help="toujours exit 0 (ne bloque pas le workflow)")
    ap.add_argument("--models", help="liste de modèles séparés par des virgules (un par avis)")
    ap.add_argument("--n", type=int, default=3, help="nombre d'avis (défaut 3)")
    ap.add_argument("--timeout", type=int, default=90)
    a = ap.parse_args()
    fail = 0 if a.soft else 1
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    base, key = load_env()
    if not key:
        print("[avis gratuits] FREELLMAPI_API_KEY absente (.env). Avis ignoré.")
        return fail
    diff = redact(drop_env_files(get_diff(a.source)))
    if not diff.strip():
        print("[avis gratuits] Diff vide, rien à relire.")
        return 0
    if len(diff) > MAX_CHARS:
        diff = diff[:MAX_CHARS] + "\n[... diff tronqué ...]"

    try:
        urllib.request.urlopen(urllib.request.Request(base + "/models", headers={"Authorization": "Bearer " + key}), timeout=5).read(1)
    except Exception as e:  # noqa: BLE001
        print(f"[avis gratuits] FreeLLMAPI injoignable sur {base} ({e}). Lance l'app FreeLLMAPI puis réessaie.")
        return fail

    slots = [[m] for m in a.models.split(",")] if a.models else SLOTS[: max(1, a.n)]
    ok = 0
    with cf.ThreadPoolExecutor(len(slots)) as ex:
        futs = {ex.submit(run_slot, base, key, s, diff, a.timeout): s[0] for s in slots}
        for f in cf.as_completed(futs):
            try:
                model, text = f.result()
                ok += 1
                print(f"\n===== Avis de {model} =====\n{text}")
            except Exception as e:  # noqa: BLE001
                print(f"\n===== {futs[f]} : échec ({e}) =====")
    print(f"\n[avis gratuits] {ok}/{len(slots)} modèle(s) ont répondu.")
    return 0 if ok or a.soft else 1


if __name__ == "__main__":
    sys.exit(main())
