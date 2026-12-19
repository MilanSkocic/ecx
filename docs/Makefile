all: code examples seealso man

.PHONY: seealso
seealso:
	./seealso

.PHONY: code
code:
	./code2man ../src/ecx.f90

.PHONY: examples
examples: 
	./example2man

.PHONY: man
man: 
	make -C man

.PHONY: clean
clean: 
	make -C man clean
