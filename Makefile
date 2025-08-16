# Makefile for Chemical Formula Parser

all: chem_parser



chem_parser: y.tab.o lex.yy.o main.o atom_table.o
	g++ -Wall -Wextra y.tab.o lex.yy.o main.o atom_table.o -o chem_parser

main.o: main.cpp
	g++ -Wall -Wextra -c main.cpp -o main.o

atom_table.o: atom_table.cpp
	g++ -Wall -Wextra -c atom_table.cpp -o atom_table.o



y.tab.c y.tab.h: formula.y
	yacc -d formula.y


y.tab.o: y.tab.c y.tab.h
	gcc -Wall -Wextra -c y.tab.c -o y.tab.o

lex.yy.c: formula.l y.tab.h
	flex formula.l

lex.yy.o: lex.yy.c y.tab.h
	gcc -Wall -Wextra -c lex.yy.c -o lex.yy.o

clean:
	rm -f lex.yy.c y.tab.c y.tab.h chem_parser .chem_input.tmp main.o atom_table.o
