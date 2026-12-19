NAME     := kill-switch
VERSION  := 0.1.0
PREFIX   ?= /usr
BINDIR   ?= $(PREFIX)/bin
UNITDIR  ?= $(PREFIX)/lib/systemd/system
SYSCONFDIR ?= /etc
DOCDIR   ?= $(PREFIX)/share/doc/$(NAME)
DESTDIR  ?=

DIST     := $(NAME)-$(VERSION)
DISTFILES := Makefile README.md LICENSE src systemd debian packaging

.PHONY: all install uninstall dist check arch rpm deb clean

all:
	@echo "Nothing to build. Use 'make install', 'make arch', 'make deb' or 'make rpm'."

install:
	install -Dm755 src/kill-switch $(DESTDIR)$(BINDIR)/kill-switch
	sed -i 's/@VERSION@/$(VERSION)/' $(DESTDIR)$(BINDIR)/kill-switch
	install -Dm644 src/kill-switch.conf $(DESTDIR)$(SYSCONFDIR)/kill-switch/kill-switch.conf
	install -Dm644 systemd/kill-switch.service $(DESTDIR)$(UNITDIR)/kill-switch.service
	install -Dm644 systemd/kill-switch-watch.service $(DESTDIR)$(UNITDIR)/kill-switch-watch.service
	install -Dm644 README.md $(DESTDIR)$(DOCDIR)/README.md

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/kill-switch
	rm -f $(DESTDIR)$(UNITDIR)/kill-switch.service $(DESTDIR)$(UNITDIR)/kill-switch-watch.service
	rm -rf $(DESTDIR)$(DOCDIR)
	@echo "Kept $(DESTDIR)$(SYSCONFDIR)/kill-switch/kill-switch.conf"

check:
	bash -n src/kill-switch
	KILL_SWITCH_CONFIG=src/kill-switch.conf bash src/kill-switch print >/dev/null

dist:
	mkdir -p dist
	tar --transform 's,^,$(DIST)/,' -czf dist/$(DIST).tar.gz $(DISTFILES)
	@echo dist/$(DIST).tar.gz

arch: dist
	mkdir -p dist/arch
	cp packaging/arch/PKGBUILD packaging/arch/kill-switch.install dist/$(DIST).tar.gz dist/arch/
	cd dist/arch && makepkg -f --cleanbuild
	@ls dist/arch/*.pkg.tar.*

rpm: dist
	rpmbuild -bb packaging/rpm/$(NAME).spec \
		--define "_sourcedir $(CURDIR)/dist" \
		--define "_topdir $(CURDIR)/dist/rpmbuild"
	@find dist/rpmbuild/RPMS -name '*.rpm'

deb:
	dpkg-buildpackage -us -uc -b
	@ls ../$(NAME)_$(VERSION)*.deb

clean:
	rm -rf dist
