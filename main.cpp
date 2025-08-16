#include <iostream>
#include <string>
#include <cstdlib>
#include <unistd.h>

extern "C" int yyparse();
extern "C" int yylex();
extern "C" void yyrestart(FILE*);

// We'll rely on the parser printing matched rules and errors. To print the final molecular
// weight, the parser will print it when a complete Formula is parsed successfully.

using namespace std;

// ANSI colors
#define COLOR_CYAN "\x1b[36m"
#define COLOR_GREEN "\x1b[32m"
#define COLOR_YELLOW "\x1b[33m"
#define COLOR_MAGENTA "\x1b[35m"
#define COLOR_BOLD_RED "\x1b[1;31m"
#define COLOR_BRIGHT_WHITE_ON_BLUE "\x1b[97;44m"
#define COLOR_RESET "\x1b[0m"

void clear_screen() {
#ifdef _WIN32
    system("cls");
#else
    system("clear");
#endif
}

string center(const string &s) {
    const int width = 80; // default console width
    int pad = (width - (int)s.size())/2;
    if (pad < 0) pad = 0;
    return string(pad, ' ') + s;
}

void title_screen() {
    clear_screen();
    cout << "\n";
    cout << center(string("\x1b[1;36mCHEMICAL FORMULA PARSER\x1b[0m")) << "\n";
    cout << center(string("\x1b[32mPowered by Flex & Yacc\x1b[0m")) << "\n\n";
}

int main() {
    while (true) {
        title_screen();
        cout << "1. Parse a chemical formula\n";
        cout << "2. Exit\n";
        cout << "Choose: ";
        string choice;
        if (!getline(cin, choice)) break;
        if (choice == "2") break;
        if (choice == "1") {
            cout << "Enter formula: ";
            string formula;
            if (!getline(cin, formula)) break;
            // Convert to uppercase so lowercase formulas are accepted (lexer also normalizes)
            for (char &c : formula) c = toupper((unsigned char)c);

            // Write to a temporary file and call lexer/parser on it
            FILE *f = fopen(".chem_input.tmp", "w");
            if (!f) { cerr << "Failed to create temp input\n"; continue; }
            fprintf(f, "%s\n", formula.c_str());
            fclose(f);

            FILE *in = fopen(".chem_input.tmp", "r");
            if (!in) { cerr << "Failed to open temp input\n"; continue; }
            yyrestart(in);
            // run parser (it will print tokens, rules, and result)
            yyparse();
            fclose(in);

            cout << COLOR_RESET << "\nPress Enter to continue...";
            string tmp; getline(cin, tmp);
        }
    }
    cout << "Bye\n";
    return 0;
}
