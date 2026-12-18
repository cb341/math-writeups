WRITEUPS := $(patsubst %/date.txt,%,$(wildcard */date.txt))
PDFS := $(addprefix dist/,$(addsuffix .pdf,$(WRITEUPS)))

.PHONY: all build check clean FORCE
.DELETE_ON_ERROR:

all: build

build: $(PDFS)
	python3 scripts/manifest.py
	cp favicon.svg dist/favicon.svg

dist/%.pdf: FORCE
	mkdir -p "$(@D)"
	typst compile --root . "$*"/*.typ "$@"

check:
	@set -e; for writeup in $(WRITEUPS); do \
		(cd "$$writeup"; \
		if [ -f lakefile.toml ] || [ -f lakefile.lean ]; then \
			lake build; \
		else \
			for proof in *.lean; do \
				[ -f "$$proof" ] || continue; \
				lean "$$proof"; \
			done; \
		fi); \
	done

clean:
	rm -rf dist

FORCE:
