# Math writeups

A small, hopefully growing collection of my maths notes, proofs, and explorations as I delve further into mathematics.

[Browse the writeups](https://cb341.dev/math-writeups/).

## Setup

Requires Make, Python 3, Typst 0.15.0, Poppler (`pdfinfo`), and Lean/Lake via Elan. The Lean version is pinned in `lean-toolchain`.

```sh
git clone https://github.com/cb341/math-writeups.git
cd math-writeups
make
```

## Development

```sh
make         # build PDFs, the HTML index, JSON manifest, and RSS feed
make check   # check Lean proofs and build Lake projects
make clean   # delete the generated dist/ directory
```

Each writeup lives in a top-level folder with a `date.txt` (YYYY-MM-DD) and one Typst paper. The paper's document metadata supplies its title and optional abstract (`#set document(description: abstract)`). Define the abstract once with `#let abstract = "..."` and render it with `#abstract`. Include standalone Lean files or a Lake project where applicable. An empty `draft` file marks a writeup as a draft or preprint. Drafts remain public and are labeled in the index and RSS feed. Remove the marker to publish a final version.

## Deployment

[GitHub Actions](.github/workflows/pages.yml) runs `make check` and `make` on pushes and pull requests. Successful builds on the default branch publish `dist/` to GitHub Pages.

The repository's **Settings > Pages** must use GitHub Actions as the build source.

The generated `dist/index.json` lists published writeups, newest first. PDFs are published directly at `dist/<slug>.pdf`. PDF paths are relative to the published site, and source paths are relative to the repository. The RSS feed is published at `rss.xml` and linked from the index. Set `WRITEUPS_SITE_URL` if publishing at a different base URL.
