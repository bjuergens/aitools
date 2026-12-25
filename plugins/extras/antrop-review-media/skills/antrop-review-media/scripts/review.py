#!/usr/bin/env python3
"""🪄 Build a self-contained review page from a spec: review.py spec.json [-o page.html]"""
import argparse, base64, json, mimetypes, re, sys
from pathlib import Path

WARN, LIMIT = 12e6, 16e6
mimetypes.add_type("audio/wav", ".wav")
mimetypes.add_type("audio/flac", ".flac")
mimetypes.add_type("audio/ogg", ".ogg")

ap = argparse.ArgumentParser(description=__doc__)
ap.add_argument("spec")
ap.add_argument("-o", "--out")
a = ap.parse_args()

spec_path = Path(a.spec)
spec = json.loads(spec_path.read_text())
base = spec_path.parent
errors = []

def fail(msg):
    errors.append(msg)

for k in ("key", "title", "items"):
    if not spec.get(k):
        fail(f"spec: missing '{k}'")
if not re.fullmatch(r"[A-Za-z0-9_-]+", str(spec.get("key", ""))):
    fail("spec: 'key' must be letters, digits, _ or -")

ids = set()
for i, item in enumerate(spec.get("items", [])):
    where = f"item {i} ({item.get('id', '?')})"
    for k in ("id", "q", "media", "choices"):
        if not item.get(k):
            fail(f"{where}: missing '{k}'")
    iid = str(item.get("id", ""))
    if iid and not re.fullmatch(r"[A-Za-z0-9_.-]+", iid):
        fail(f"{where}: 'id' must be letters, digits, _ . or -")
    if iid in ids:
        fail(f"{where}: duplicate id")
    ids.add(iid)
    media = []
    for m in item.get("media", []):
        p = base / m if (base / m).exists() else Path(m)
        mime = mimetypes.guess_type(m)[0] or ""
        if not p.is_file():
            fail(f"{where}: file not found: {m}")
        elif mime.split("/")[0] not in ("audio", "image", "video"):
            fail(f"{where}: not audio, image or video: {m}")
        else:
            data = base64.b64encode(p.read_bytes()).decode()
            media.append({"name": Path(m).name, "src": f"data:{mime};base64,{data}"})
    item["media"] = media

if errors:
    sys.exit("\n".join(errors))

tpl = (Path(__file__).parent / "page.html").read_text()
spec_json = json.dumps(spec).replace("<", "\\u003c")
html = tpl.replace("__TITLE__", spec["title"].replace("&", "&amp;").replace("<", "&lt;"), 1)
html = html.replace("__SPEC__", spec_json, 1)

out = Path(a.out) if a.out else spec_path.with_suffix(".html")
out.write_text(html)
size = out.stat().st_size
print(f"{out} ({size / 1e6:.1f} MB, {len(spec['items'])} items)")
if size > LIMIT:
    sys.exit("too big: artifacts cap at 16 MB; shrink the media")
if size > WARN:
    print("warning: over 12 MB; artifacts cap at 16 MB", file=sys.stderr)
