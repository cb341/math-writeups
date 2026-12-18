"""Generate the public index, manifest, and RSS feed from compiled PDFs."""

import json
import os
import re
import subprocess
from datetime import date, datetime, timezone
from email.utils import format_datetime
from html import escape
from pathlib import Path
from urllib.parse import quote
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
PDF_METADATA = {
    "dc": "http://purl.org/dc/elements/1.1/",
    "rdf": "http://www.w3.org/1999/02/22-rdf-syntax-ns#",
}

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
    pdf = Path(f"{slug}.pdf")
    metadata = ET.fromstring(subprocess.check_output(
        ["pdfinfo", "-meta", str(DIST / pdf)],
        encoding="utf-8",
    ))
    title = metadata.findtext(".//dc:title/rdf:Alt/rdf:li", namespaces=PDF_METADATA)
    if not title or not title.strip():
        raise SystemExit(f"{papers[0].name}: missing document title")

    entry = {
        "title": title.strip(),
        "date": published.isoformat(),
        "draft": (folder / "draft").is_file(),
        "slug": slug,
        "pdf": pdf.as_posix(),
        "source_path": slug,
    }
    abstract = metadata.findtext(".//dc:description/rdf:Alt/rdf:li", namespaces=PDF_METADATA)
    if abstract and abstract.strip():
        entry["abstract"] = abstract.strip()

    entries.append(entry)

entries.sort(key=lambda entry: (entry["date"], entry["slug"]), reverse=True)
DIST.mkdir(exist_ok=True)
(DIST / "index.json").write_text(
    json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8",
)

branch = quote(os.environ.get("GITHUB_REF_NAME", "master"), safe="")
source_base = f"https://github.com/cb341/math-writeups/tree/{branch}/"
rows = []
for entry in entries:
    pdf_url = quote(entry["pdf"], safe="/")
    filename = escape(Path(entry["pdf"]).name)
    published = entry["date"]
    title = escape(entry["title"])
    draft_label = " <small>[draft]</small>" if entry["draft"] else ""
    source_url = source_base + quote(entry["source_path"], safe="/")
    rows.append(f"""          <tr>
            <td><a href="{pdf_url}">{filename}</a></td>
            <td><time datetime="{published}">{published}</time></td>
            <td>{title}{draft_label}</td>
            <td><a href="{source_url}">source</a></td>
          </tr>""")

template = (ROOT / "index.html").read_text(encoding="utf-8")
table_rows = "\n".join(rows) or '          <tr><td colspan="4">No writeups yet.</td></tr>'
(DIST / "index.html").write_text(
    template.replace("<!-- writeups -->", table_rows),
    encoding="utf-8",
)

site_url = os.environ.get("WRITEUPS_SITE_URL", "https://cb341.dev/math-writeups/").rstrip("/") + "/"
atom = "http://www.w3.org/2005/Atom"
ET.register_namespace("atom", atom)

rss = ET.Element("rss", version="2.0")
channel = ET.SubElement(rss, "channel")
ET.SubElement(channel, "title").text = "Math writeups"
ET.SubElement(channel, "link").text = site_url
ET.SubElement(channel, "description").text = "Mathematical notes, proofs, and explorations."
ET.SubElement(channel, "language").text = "en"
ET.SubElement(
    channel, f"{{{atom}}}link",
    href=site_url + "rss.xml", rel="self", type="application/rss+xml",
)

for entry in entries:
    pdf_url = site_url + quote(entry["pdf"], safe="/")
    source_url = source_base + quote(entry["source_path"], safe="/")
    published = datetime.fromisoformat(entry["date"]).replace(tzinfo=timezone.utc)
    item = ET.SubElement(channel, "item")
    ET.SubElement(item, "title").text = entry["title"] + (" [draft]" if entry["draft"] else "")
    ET.SubElement(item, "link").text = pdf_url
    ET.SubElement(item, "guid").text = pdf_url
    ET.SubElement(item, "pubDate").text = format_datetime(published, usegmt=True)
    ET.SubElement(item, "description").text = (
        f'<p><a href="{escape(pdf_url)}">PDF</a> | '
        f'<a href="{escape(source_url)}">Source files</a></p>'
    )

ET.indent(rss)
ET.ElementTree(rss).write(DIST / "rss.xml", encoding="utf-8", xml_declaration=True)

# Remove PDFs belonging to deleted or renamed source documents.
expected = {DIST / entry["pdf"] for entry in entries}
for pdf in DIST.rglob("*.pdf"):
    if pdf not in expected:
        pdf.unlink()
