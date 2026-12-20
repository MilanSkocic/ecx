all: 
	./f2man ../src/ecx.f90
	./c2man ../include/ecx.h
	./seealso
	./example2man
	make -C man
	./man2index

.PHONY: clean
clean: 
	make -C man clean
