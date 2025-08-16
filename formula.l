%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "y.tab.h"

extern int yylineno;

// C-accessible atomic mass function provided by atom_table.cpp
double atomic_mass(const char *sym);

// Helper to uppercase a string in-place
static char *uppercase_strdup(const char *s) {
    size_t n = strlen(s);
    char *t = (char*)malloc(n+1);
    for (size_t i = 0; i < n; ++i) t[i] = (char)toupper((unsigned char)s[i]);
    t[n] = '\0';
    return t;
}

// ANSI colors
#define COLOR_GREEN "\x1b[32m"
#define COLOR_YELLOW "\x1b[33m"
#define COLOR_MAGENTA "\x1b[35m"
#define COLOR_RESET "\x1b[0m"
%}

%%
[ \t\r]+           ; /* ignore spaces and tabs */
"\n"               ;
[()]{1}            { if (yytext[0]=='(') { printf(COLOR_MAGENTA "LPAREN '('\n" COLOR_RESET); return LPAREN; } else { printf(COLOR_MAGENTA "RPAREN ')'\n" COLOR_RESET); return RPAREN; } }

([A-Za-z]{2})      {
    /* Try two-letter symbols first (user may type CL or Cl or cl). If the
       uppercase two-letter string is a known element, return it; otherwise
       push back the second character and treat as a single-letter element. */
    char *sym2 = uppercase_strdup(yytext);
    double m = atomic_mass(sym2);
    if (m >= 0.0) {
        yylval.str = sym2;
        printf(COLOR_GREEN "ELEMENT(%s)\n" COLOR_RESET, sym2);
        return ELEMENT;
    } else {
        /* fallback: unput second char and return first-letter element */
        unput(yytext[1]);
        char one[2] = { yytext[0], '\0' };
        char *sym1 = uppercase_strdup(one);
        yylval.str = sym1;
        printf(COLOR_GREEN "ELEMENT(%s)\n" COLOR_RESET, sym1);
        free(sym2);
        return ELEMENT;
    }
}

([A-Za-z])         {
    char *sym = uppercase_strdup(yytext);
    yylval.str = sym; /* will be freed by parser */
    printf(COLOR_GREEN "ELEMENT(%s)\n" COLOR_RESET, sym);
    return ELEMENT;
}
[0-9]+              {
    yylval.ival = atoi(yytext);
    printf(COLOR_YELLOW "NUMBER(%s)\n" COLOR_RESET, yytext);
    return NUMBER;
}
.                   { /* unknown character */
    fprintf(stderr, "Unknown character: %s\n", yytext);
}
%%

int yywrap(void) { return 1; }
