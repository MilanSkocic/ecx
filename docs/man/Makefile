include ../../make.in

MANSRC=$(wildcard *.3.man) $(wildcard *.1.man) $(wildcard *.7.man)
MAN=$(patsubst %.man, %, $(MANSRC))
MANPDF=$(patsubst %, %.pdf, $(MAN))
MANTXT=$(patsubst %, %.txt, $(MAN))
MANGZ=$(patsubst %, %.gz, $(MAN))
MANHTML=$(patsubst %, %.html, $(MAN))

all: $(MAN) $(MANGZ) $(MANPDF) $(MANTXT) $(MANHTML) tmp

ecx.1: ecx.1.man
	cat $< seealso.tmp > tmp
	sed -E "s/@VERSION@/$(FPM_VERSION)/g;s/@DATE@/$(shell date +'%d %B %Y')/g" tmp > $@
	rm -rfv tmp

ecx.7: ecx.7.man
	cat $< examples.tmp seealso.tmp > tmp
	sed -E "s/@VERSION@/$(FPM_VERSION)/g;s/@LIBNAME@/$(FPM_NAME)/g;s/@DATE@/$(shell date +'%d %B %Y')/g" tmp > $@
	rm -rfv tmp

ecx_%.3: ecx_%.3.man
	cat $< seealso.tmp > tmp
	sed -E "s/@VERSION@/$(FPM_VERSION)/g;s/@LIBNAME@/$(FPM_NAME)/g;s/@DATE@/$(shell date +'%d %B %Y')/g" tmp > $@
	rm -rfv tmp

pyecx_%.3: pyecx_%.3.man
	cat $< seealso.tmp > tmp
	sed -E "s/@VERSION@/$(FPM_VERSION)/g;s/@LIBNAME@/$(FPM_NAME)/g;s/@DATE@/$(shell date +'%d %B %Y')/g" tmp > $@
	rm -rfv tmp

%.pdf: %
	man -l -Tpdf $< > $@

%.html: %
	man -l -Thtml $< > $@

%.gz: %
	gzip -fk $^ > $@

%.txt: %
	man -l $< > $@

.PHONY: tmp
tmp:
	rm -fv *.tmp

.PHONY: clean
clean:
	rm -fv $(MAN) $(MANGZ) $(MANPDF) $(MANTXT) $(MANHTML)
