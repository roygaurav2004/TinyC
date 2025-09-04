start:
	yacc -d tinyC2_22CS10080_22CS10082.y
	lex  tinyC2_22CS10080_22CS10082.l
	g++ -w tinyC2_22CS10080_22CS10082.cpp
	./a.out < input_22CS10080_22CS10082.c > output_22CS10080_22CS10082.txt

clean:
	rm a.out lex.yy.c y.tab.c y.tab.h