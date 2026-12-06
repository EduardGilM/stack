#!/usr/bin/env python3
"""Build standalone HTML files from src/template.html + src/scenes/*.glsl.

    python3 build.py            -> dist/*.html + dist/index.html + dist/viewer.html
    python3 build.py --check    -> also compile every shader with glslangValidator
"""
import html
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).parent
TEMPLATE = (ROOT / "src" / "template.html").read_text()
FRAG_RE = re.compile(r'<script id="frag" type="x-shader/x-fragment">(.*?)</script>', re.S)


def build():
    dist = ROOT / "dist"
    dist.mkdir(exist_ok=True)
    pages = []
    def order(path):  # numeric prefix first, so "100-x" comes after "99-y"
        m = re.match(r"(\d+)", path.stem)
        return (int(m.group(1)) if m else 10**9, path.stem)

    for scene in sorted((ROOT / "src" / "scenes").glob("*.glsl"), key=order):
        src = scene.read_text()
        m = re.match(r"//\s*title:\s*(.+)", src)
        title = m.group(1).strip() if m else scene.stem
        out = dist / f"{scene.stem}.html"
        out.write_text(TEMPLATE.replace("__TITLE__", html.escape(title)).replace("/*__SCENE__*/", src))
        pages.append((out.name, title))
    links = "\n".join(f'  <li><a href="{n}">{html.escape(t)}</a></li>' for n, t in pages)
    (dist / "index.html").write_text(
        '<!DOCTYPE html><html lang="es"><meta charset="utf-8"><title>Dot scenes</title>'
        '<style>body{font:16px system-ui;background:#0b0f14;color:#ddd;padding:2rem}a{color:#8cc8ff}</style>'
        f"<h1>Dot scenes</h1><ol>\n{links}\n</ol></html>\n"
    )
    (dist / "viewer.html").write_text(
        (ROOT / "src" / "viewer.html").read_text().replace(
            "/*__PAGES__*/", json.dumps([{"file": n, "title": t} for n, t in pages], ensure_ascii=False)
        )
    )
    return [dist / n for n, _ in pages]


def check(files):
    ok = True
    for f in files:
        frag = FRAG_RE.search(f.read_text()).group(1)
        with tempfile.NamedTemporaryFile("w", suffix=".frag", delete=False) as tmp:
            tmp.write(frag)
        r = subprocess.run(["glslangValidator", tmp.name], capture_output=True, text=True)
        if r.returncode != 0:
            ok = False
            print(f"FAIL {f.name}\n{r.stdout}{r.stderr}")
        else:
            print(f"ok   {f.name}")
    return ok


if __name__ == "__main__":
    files = build()
    if "--check" in sys.argv and not check(files):
        sys.exit(1)
