PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

.PHONY: install test
install:
	install -Dm755 bin/packager "$(DESTDIR)$(BINDIR)/packager"

test:
	bash -n bin/packager
	bash tests/cli.sh
