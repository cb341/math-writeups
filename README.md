# Math writeups

Mathematical explorations and proofs with Lean and Typst.

## Development

Requires Typst, Lean/Lake (via Elan), Python 3, and Poppler (`pdfinfo`).

```sh
make         # compile PDFs, index page, and index.json
make check   # check Lean proofs / build Lake projects
make clean   # remove generated output
```

## Add a writeup

Create a folder named after the writeup.

```text
exploring-notations-for-proofs/
  date.txt
  sequent-set-distributivity.typ
  SetDistributivity.lean
```

Put the publication date (YYYY-MM-DD) in `date.txt` and the title in
Typst's `#set document(title: "...")`. Each folder has one top-level
Typst paper. Lean files are optional. A folder can also contain its own
Lake project.

## Publishing

GitHub Actions checks the proofs, runs `make`, and publishes `dist/`
to GitHub Pages on the default branch. Enable GitHub Actions under the
repository's Pages settings.

The published index lists all writeups with PDF and GitHub source links.
The website reads `index.json` and resolves each entry's `pdf` relative
to the manifest URL and `source_path` relative to the repository's
default-branch tree URL. The manifest is generated automatically, newest first.
