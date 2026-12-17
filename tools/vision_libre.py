"""Analyse d'images par les IA gratuites (OmniRoute, fournisseurs gratuits). Usage :
    python tools\\vision_libre.py "consigne" sortie.md image1.jpg image2.jpg ...
N'envoie que des images du jeu ou de la référence, jamais de données privées."""
import base64, json, os, sys, urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from free_review import load_env  # noqa: E402


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    task, out, *images = sys.argv[1:]
    load_env()
    base = os.environ.get("OMNIROUTE_BASE_URL", "http://127.0.0.1:20128/v1").rstrip("/")
    key = os.environ.get("OMNIROUTE_API_KEY", "")
    content = [{"type": "text", "text": task}]
    for name in images:
        data = base64.b64encode(Path(name).read_bytes()).decode()
        mime = "image/png" if name.endswith(".png") else "image/jpeg"
        content += [{"type": "text", "text": f"Image {Path(name).name} :"},
                    {"type": "image_url", "image_url": {"url": f"data:{mime};base64,{data}"}}]
    errors = []
    for model in ("gemini/gemini-3.5-flash-lite", "gemini/gemini-3.1-flash-lite", "gemini/gemini-flash-lite-latest", "auto/best-free"):
        body = json.dumps({"model": model, "temperature": 0.1, "max_tokens": 4000, "stream": False,
                           "messages": [{"role": "user", "content": content}]}).encode()
        req = urllib.request.Request(base + "/chat/completions", data=body, headers={
            "Content-Type": "application/json", "Authorization": "Bearer " + key})
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                data = json.load(r)
            text = data["choices"][0]["message"]["content"].strip()
            Path(out).write_text(f"<!-- {data.get('model', model)} · {', '.join(Path(i).name for i in images)} -->\n{text}\n", encoding="utf-8")
            print(f"ok {out} ({data.get('model', model)}, {len(text)} car.)")
            return
        except Exception as e:  # modèle indisponible : on tente le suivant
            errors.append(f"{model}: {e}")
    print("ÉCHEC " + " | ".join(errors))
    sys.exit(1)


if __name__ == "__main__":
    main()
