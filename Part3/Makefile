BASE=ass5_22CS10080_22CS10082

run : a.out
	./a.out < ./test-inputs/$(BASE)_test2.c > ./test-outputs/$(BASE)_quads1.out
	./a.out < ./test-inputs/$(BASE)_test2.c > ./test-outputs/$(BASE)_quads2.out
	./a.out < ./test-inputs/$(BASE)_test3.c > ./test-outputs/$(BASE)_quads3.out
	./a.out < ./test-inputs/$(BASE)_test4.c > ./test-outputs/$(BASE)_quads4.out
	./a.out < ./test-inputs/$(BASE)_test5.c > ./test-outputs/$(BASE)_quads5.out
	./a.out < ./test-inputs/$(BASE)_test6.c > ./test-outputs/$(BASE)_quads6.out
	
a.out: $(BASE)_translator.cxx
	g++ -w $(BASE)_translator.cxx

$(BASE)_translator.cxx: $(BASE).tab.c lex.yy.c

$(BASE).tab.c : 
	bison -dtv $(BASE).y

lex.yy.c : 
	lex $(BASE).l

clean:
	rm lex.yy.c a.out $(BASE).tab.c $(BASE).tab.h $(BASE).output