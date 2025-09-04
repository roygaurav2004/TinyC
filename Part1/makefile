start: a.out
	./a.out < ass3_22CS10080_22CS10082_test.c

a.out: lex.yy.c
	g++ ass3_22CS10080_22CS10082.cpp

lex.yy.c:
	lex  ass3_22CS10080_22CS10082.l 

clean:
	rm a.out lex.yy.c