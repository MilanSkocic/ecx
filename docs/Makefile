all: 
	./scripts/f2man ../src/ecx.f90
	./scripts/c2man ../include/ecx.h
	./scripts/py2man ../py/src/pyecx/__init__.py
	./scripts/seealso
	./scripts/example2man
	make -C man
	./scripts/man2index

.PHONY: clean
clean: 
	make -C man clean
