WRITEUPS := $(patsubst %/date.txt,%,$(wildcard */date.txt))
PAPERS := $(foreach writeup,$(WRITEUPS),$(wildcard $(writeup)/*.typ))
PDFS := $(patsubst %.typ,dist/%.pdf,$(PAPERS))

.PHONY: all build check clean FORCE
.DELETE_ON_ERROR:

all: build

build: $(PDFS)
	python3 scripts/manifest.py
	cp favicon.svg dist/favicon.svg

dist/%.pdf: %.typ FORCE
	mkdir -p "$(@D)"
	typst compile --root . "$<" "$@"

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
