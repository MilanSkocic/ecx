all: code example man

.PHONY: seealso
seealso:
	./seealso

.PHONY: code
code:
	./code2man ../../src/ecx.f90

.PHONY: examples
examples: 
	./concatex

.PHONY: man
man: 
	make -C man

.PHONY: clean
clean: 
	make -C man clean
