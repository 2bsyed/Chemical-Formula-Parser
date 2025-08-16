%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// ANSI colors
#define COLOR_CYAN "\x1b[36m"
#define COLOR_BOLD_RED "\x1b[1;31m"
#define COLOR_BRIGHT_WHITE_ON_BLUE "\x1b[97;44m"
#define COLOR_RESET "\x1b[0m"

extern int yylex();
extern int yylineno;
void yyerror(const char *s);

/* C-style declaration for atomic_mass exposed from atom_table.cpp */
double atomic_mass(const char *sym);

%}

%start Input

%union { char *str; int ival; double weight; }

%token <str> ELEMENT
%token <ival> NUMBER
%token LPAREN RPAREN

%type <weight> Formula Term Group Input

%%

Formula:
      /* empty */ { $$ = 0.0; printf(COLOR_CYAN "Matched: Formula -> ε\n" COLOR_RESET); }
    | Term Formula { printf(COLOR_CYAN "Matched: Formula -> Term Formula\n" COLOR_RESET); $$ = $1 + $2; }
    ;

/* top-level wrapper to print final result */
Input:
    Formula {
        printf(COLOR_CYAN "Parsing complete.\n" COLOR_RESET);
        printf(COLOR_BRIGHT_WHITE_ON_BLUE "Valid formula\nMolecular Weight: %.3f\n" COLOR_RESET, $1);
        $$ = $1;
    }
    ;

Term:
      ELEMENT NUMBER {
          printf(COLOR_CYAN "Matched: Term -> Element Number\n" COLOR_RESET);
          double mass = atomic_mass($1);
          if (mass < 0.0) { printf(COLOR_BOLD_RED "Unknown element: %s\n" COLOR_RESET, $1); free($1); YYERROR; }
          $$ = mass * $2;
          free($1);
      }
    | ELEMENT {
          printf(COLOR_CYAN "Matched: Term -> Element\n" COLOR_RESET);
          double mass = atomic_mass($1);
          if (mass < 0.0) { printf(COLOR_BOLD_RED "Unknown element: %s\n" COLOR_RESET, $1); free($1); YYERROR; }
          $$ = mass;
          free($1);
      }
    | Group NUMBER {
          printf(COLOR_CYAN "Matched: Term -> Group Number\n" COLOR_RESET);
          $$ = $1 * $2;
      }
    | Group {
          printf(COLOR_CYAN "Matched: Term -> Group\n" COLOR_RESET);
          $$ = $1;
      }
    ;

Group:
    LPAREN Formula RPAREN {
        printf(COLOR_CYAN "Matched: Group -> '(' Formula ')'\n" COLOR_RESET);
        $$ = $2;
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, COLOR_BOLD_RED "Syntax Error: %s at line %d\n" COLOR_RESET, s, yylineno);
}

/* yywrap is provided by the lexer (flex); do not define here to avoid duplicate symbol */

/* Entry wrapper used by main to parse one line and print final weight */
int parse_formula() {
    extern int yyparse();
    return yyparse();
}
