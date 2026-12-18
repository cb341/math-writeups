"""Generate the website catalog from compiled PDFs and publication dates."""

import json
import os
import re
import subprocess
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"

entries = []
for date_file in sorted(ROOT.glob("*/date.txt")):
    folder = date_file.parent
    slug = folder.name
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", slug):
        raise SystemExit(f"Invalid writeup slug: {slug}")

    papers = list(folder.glob("*.typ"))
    if len(papers) != 1:
        raise SystemExit(f"{folder.name}: expected one top-level .typ document")

    published = date.fromisoformat(date_file.read_text().strip())
    pdf = papers[0].relative_to(ROOT).with_suffix(".pdf")
    info = subprocess.check_output(
        ["pdfinfo", "-enc", "UTF-8", str(DIST / pdf)],
        encoding="utf-8",
        env={**os.environ, "LC_ALL": "C"},
    )
    title = re.search(r"^Title:[ \t]*(.+)$", info, re.MULTILINE)
    if not title or not title[1].strip():
        raise SystemExit(f"{papers[0].name}: missing document title")

    entries.append({
        "title": title[1].strip(),
        "date": published.isoformat(),
        "slug": slug,
        "pdf": pdf.as_posix(),
        "source_path": slug,
    })

entries.sort(key=lambda entry: (entry["date"], entry["slug"]), reverse=True)
DIST.mkdir(exist_ok=True)
(DIST / "index.json").write_text(
    json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8",
)

# Remove PDFs belonging to deleted or renamed source documents.
expected = {DIST / entry["pdf"] for entry in entries}
for pdf in DIST.rglob("*.pdf"):
    if pdf not in expected:
        pdf.unlink()
