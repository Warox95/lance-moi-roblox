"""Tableau de bord local de RobloxGames. Arrêt avec Ctrl+C."""
import errno
import heapq
import json
import os
import re
import shutil
import subprocess
import webbrowser
from datetime import datetime
from html import escape
from http.client import HTTPConnection, HTTPException
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, quote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
ADDRESS = ("127.0.0.1", 8765)
GAME = "docs/jeux/lance-moi/"
BOARD = "docs/00 Tableau de bord.md"


def document(name):
    if not name or ":" in name or "\\" in name or name.startswith("/"):
        raise ValueError
    parts = name.split("/")
    if any(p.rstrip(" .").lower() in ("", ".env", ".git") for p in parts):
        raise ValueError
    path = (ROOT / name).resolve(strict=True)
    relative = path.relative_to(ROOT)
    if path.suffix.lower() != ".md" or not name.lower().endswith(".md"):
        raise ValueError
    if any(p.lower() in (".env", ".git") for p in relative.parts) or not path.is_file():
        raise ValueError
    return path


def read(name):
    try:
        return document(name).read_text(encoding="utf-8-sig", errors="replace")
    except (ValueError, OSError, RuntimeError):
        return "Document indisponible."


def link(name, label):
    return f'<a href="/lire?f={quote(name)}">{escape(label)}</a>'


def inline(line):
    chunks = line.split(chr(96))
    for i, chunk in enumerate(chunks):
        safe = escape(chunk)
        if i % 2:
            chunks[i] = f"<code>{safe}</code>"
        else:
            chunks[i] = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", safe)
    return "".join(chunks)


def markdown(source):
    lines = source.splitlines()
    out = []
    i = 0

    def cells(row):
        return [s.strip() for s in row.strip().strip("|").split("|")]

    while i < len(lines):
        line = lines[i].strip()
        i += 1
        if not line:
            continue
        heading = re.match(r"^(#{1,6})\s+(.+)", line)
        if line.startswith(chr(96) * 3):
            start = i
            while i < len(lines) and not lines[i].lstrip().startswith(chr(96) * 3):
                i += 1
            out.append("<pre><code>" + escape("\n".join(lines[start:i])) + "</code></pre>")
            i += 1
        elif heading:
            level = min(6, len(heading[1]) + 1)
            out.append(f"<h{level}>{inline(heading[2])}</h{level}>")
        elif "|" in line and i < len(lines) and "|" in lines[i] and all(
            re.fullmatch(r":?-{2,}:?", c) for c in cells(lines[i])
        ):
            i += 1
            out.append('<div class="scroll"><table>')
            tag = "th"
            while True:
                out.append("<tr>" + "".join(
                    f"<{tag}>{inline(c)}</{tag}>" for c in cells(line)
                ) + "</tr>")
                if i >= len(lines) or "|" not in lines[i] or not lines[i].strip():
                    break
                line, tag = lines[i], "td"
                i += 1
            out.append("</table></div>")
        elif re.match(r"^(?:[-*+]|\d+[.)])\s+", line):
            ordered = line[0].isdigit()
            tag = "ol" if ordered else "ul"
            marker = r"^\d+[.)]\s+" if ordered else r"^[-*+]\s+"
            out.append(f"<{tag}>")
            i -= 1
            while i < len(lines) and re.match(marker, lines[i].strip()):
                item = re.sub(marker, "", lines[i].strip())
                item = re.sub(r"^\[([ xX])\]", lambda m: "☐" if m[1] == " " else "☑", item)
                out.append(f"<li>{inline(item)}</li>")
                i += 1
            out.append(f"</{tag}>")
        elif line == "---":
            out.append("<hr>")
        else:
            out.append(f"<p>{inline(line)}</p>")
    return "".join(out)


def date(stamp):
    return datetime.fromtimestamp(stamp).strftime("%d/%m/%Y à %H:%M")


def files(pattern):
    for path in sorted(ROOT.glob(pattern)):
        name = path.relative_to(ROOT).as_posix()
        try:
            yield name, read(name), date(document(name).stat().st_mtime)
        except (OSError, ValueError, RuntimeError):
            continue


def metadata(source):
    block = re.match(r"^---\s*\n(.*?)\n---(?:\n|$)", source, re.S)
    values = {}
    if block:
        for key, value in re.findall(
            r"^(name|description|model):[ \t]*(.*(?:\n[ \t]+.*)*)", block[1], re.M
        ):
            value = re.sub(r"^[>|][-+]?\s*", "", value)
            values[key] = " ".join(value.split()).strip("\"'")
    return values


def catalogue(skills):
    pattern = ".claude/skills/*/SKILL.md" if skills else ".claude/agents/*.md"
    items = []
    for path, source, modified in files(pattern):
        data = metadata(source)
        name = data.get("name") or (Path(path).parent.name if skills else Path(path).stem)
        badge = "<mark>Roblox</mark>" if skills and name.startswith("roblox-") else ""
        detail = "Modifié le " + modified if skills else "Modèle · " + data.get("model", "non précisé")
        items.append(f'<article><b>{escape(name)}</b> {badge}'
                     f'<p>{escape(data.get("description", ""))}</p><small>{escape(detail)}</small></article>')
    return '<div class="grid">' + "".join(items) + "</div>" if items else "Aucun élément."


def progress():
    source = read(GAME + "PLAN.md")
    checks = re.findall(r"^[ \t]*- \[([ xX])\]", source, re.M)
    result = ""
    if checks:
        done = len(checks) - checks.count(" ")
        result = (f"<b>{done / len(checks):.0%} · {done} sur {len(checks)} tâches terminées</b>"
                  f'<progress value="{done}" max="{len(checks)}"></progress>')
    stages = []
    headings = []
    in_steps = False
    for line in source.splitlines():
        if line.startswith("## "):
            in_steps = bool(re.search("étapes|sprints", line, re.I))
        if line.startswith("##"):
            headings.append(line.lstrip("# "))
        if in_steps and line.startswith("|"):
            title = line.split("|")[1].strip()
            if re.match(r"(?:\*\*)?(?:S\d|Sprint|Étape|\d)", title, re.I) and title.lower() not in ("étape", "sprint"):
                stages.append(title)
    titles = stages or headings
    if titles:
        result += "<ul>" + "".join(f"<li>{inline(t)}</li>" for t in titles) + "</ul>"
    return result + link(GAME + "GDD.md", "Lire la conception du jeu (GDD)") + " · " + link(GAME + "PLAN.md", "Lire le plan")


def research():
    rows = []
    for path, source, modified in sorted(files("docs/recherche/*.md"),
                                         key=lambda row: Path(row[0]).name != "RAPPORT.md"):
        title = re.search(r"^#\s+(.+)$", source, re.M)
        rows.append(row_html(link(path, title[1] if title else Path(path).stem), modified))
    return "".join(rows) or "Aucune recherche."


def row_html(label, modified):
    return f'<div class="row"><span>{label}</span><small>{modified}</small></div>'


def activity():
    def entries():
        for base, dirs, names in os.walk(ROOT):
            dirs[:] = [d for d in dirs if d.lower() not in {".git", "brut", "node_modules", ".env"}
                       and not getattr(os.path, "isjunction", os.path.islink)(os.path.join(base, d))]
            for name in names:
                if name.lower() in {".env", ".git"}:
                    continue
                path = Path(base) / name
                try:
                    yield path.lstat().st_mtime, path.relative_to(ROOT).as_posix()
                except OSError:
                    continue

    return "".join(row_html(escape(name), date(stamp))
                   for stamp, name in heapq.nlargest(15, entries()))


def models():
    connection = HTTPConnection("127.0.0.1", 31415, timeout=2)
    try:
        env = (ROOT / ".env").read_text(encoding="utf-8-sig")
        match = re.search(r"^[ \t]*FREELLMAPI_API_KEY[ \t]*=([^\r\n]+)", env, re.M)
        if match:
            key = match[1].strip().strip("\"'")
            if key and key.isprintable():
                connection.request("GET", "/v1/models", headers={"Authorization": "Bearer " + key})
                response = connection.getresponse()
                if response.status == 200:
                    data = json.loads(response.read(4_000_000))
                    if isinstance(data, dict) and isinstance(data.get("data"), list):
                        return f'OK · {len(data["data"])} modèles'
    except (OSError, HTTPException, ValueError):
        pass
    finally:
        connection.close()
    return "erreur"


def codex():
    try:
        status = subprocess.run([shutil.which("codex") or "codex", "login", "status"],
                                stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                stderr=subprocess.DEVNULL, timeout=5)
        return "oui" if status.returncode == 0 else "non"
    except (OSError, subprocess.TimeoutExpired):
        return "non"


STYLE = """
*{box-sizing:border-box}
body{margin:0 auto;padding:24px 4%;max-width:1180px;background:#f3f6f7;color:#203449;
font:16px/1.55 system-ui,sans-serif;overflow-wrap:anywhere}
header,.row{display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:8px}
h1,h2,h3{line-height:1.25;margin:.6em 0}h2{font-size:1.35rem}
section{background:white;border:1px solid #dae3e7;border-radius:16px;padding:clamp(14px,3vw,30px);margin:18px 0}
section>:first-child{margin-top:0}p,ul,ol{margin:.5em 0}li{margin:.3em 0}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,290px),1fr));gap:12px}
article{background:#f5f8fa;border-radius:10px;padding:16px}
small{color:#526779}mark{background:#d6f5ea;color:#075b4e;padding:2px 7px;border-radius:6px;font-size:.8rem}
.row{border-top:1px solid #e1e9ee;padding:10px 0}
a{color:#006b64;text-underline-offset:3px}a:hover{color:#003f3a}
.scroll,pre{overflow:auto}code{background:#edf2f6;padding:2px 4px;border-radius:4px}
pre{background:#edf2f6;padding:14px}table{border-collapse:collapse;width:100%;font-size:.94rem}
th,td{text-align:left;padding:9px;border:1px solid #dce5eb;min-width:8rem}th{background:#eef4f7}
progress{display:block;width:100%;accent-color:#087568;margin:10px 0}
"""


def dashboard():
    board = re.sub(r"\A# [^\n]*\n", "", read(BOARD))
    sections = [
        ("Où on en est", markdown(board)),
        ("Jeu Lance-moi", progress()),
        ("Skills prêts", catalogue(True)),
        ("Agents", catalogue(False)),
        ("Recherche", research()),
        ("Activité récente", activity()),
        ("IA", f"FreeLLMAPI · {models()}<br>Codex connecté · {codex()}"),
    ]
    nav = " · ".join(f'<a href="#s{i}">{title}</a>' for i, (title, _) in enumerate(sections))
    return (f'<header><h1>RobloxGames</h1><small>Mis à jour le {date(datetime.now().timestamp())}'
            f' · Actualisation toutes les 20 s</small></header><nav>{nav}</nav>' +
            "".join(f'<section id="s{i}"><h2>{title}</h2>{body}</section>'
                    for i, (title, body) in enumerate(sections)))


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        port = self.server.server_port
        if self.headers.get("Host") not in (f"127.0.0.1:{port}", f"localhost:{port}"):
            self.send_error(403)
            return
        try:
            url = urlsplit(self.path)
            refresh = ""
            if url.path == "/":
                refresh = '<meta http-equiv="refresh" content="20">'
                body = dashboard()
            elif url.path == "/lire":
                path = document(parse_qs(url.query).get("f", [""])[0])
                source = path.read_text(encoding="utf-8-sig", errors="replace")
                body = '<a href="/">← Tableau de bord</a><section>' + markdown(source) + "</section>"
            else:
                raise ValueError
        except (ValueError, RuntimeError, OSError):
            self.send_error(404, "Document introuvable")
            return
        page = (f'<!doctype html><html lang="fr"><head><meta charset="utf-8">{refresh}'
                '<meta name="viewport" content="width=device-width, initial-scale=1">'
                f'<title>RobloxGames · Tableau de bord</title><style>{STYLE}</style></head>'
                f'<body>{body}</body></html>').encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; frame-ancestors 'none'")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        self.wfile.write(page)


if __name__ == "__main__":
    try:
        server = ThreadingHTTPServer(ADDRESS, Handler)
    except OSError as error:
        if error.errno != errno.EADDRINUSE and getattr(error, "winerror", None) not in (10013, 10048):
            raise
        print("Port 8765 indisponible, utilisation d’un port local libre.")
        server = ThreadingHTTPServer((ADDRESS[0], 0), Handler)
    with server:
        url = f"http://127.0.0.1:{server.server_port}"
        print(f"Tableau de bord sur {url} · Ctrl+C pour arrêter", flush=True)
        try:
            webbrowser.open(url)
            server.serve_forever()
        except KeyboardInterrupt:
            pass
