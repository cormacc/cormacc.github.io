.PHONY: help build export hugo serve clean distclean

EMACS ?= emacs
HUGO  ?= hugo

help:
	@echo "Targets:"
	@echo "  make export    Run ox-hugo to convert content-org/ -> content/"
	@echo "  make hugo      Run hugo to render content/ -> public/"
	@echo "  make build     export + hugo (the full publish pipeline)"
	@echo "  make serve     Live-reload dev server (hugo server -D)"
	@echo "  make clean     Remove generated content/ and public/"
	@echo "  make distclean Also remove the project-local Emacs package store"

export:
	$(EMACS) --batch --quick --load publish.el

hugo:
	$(HUGO) --minify

build: export hugo

serve: export
	$(HUGO) server -D --bind 127.0.0.1 --port 1313

clean:
	rm -rf public resources .hugo_build.lock
	# content/ is regenerated from content-org/ on every export; safe to wipe.
	rm -rf content

distclean: clean
	rm -rf .elpa
