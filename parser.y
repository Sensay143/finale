%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;
void yyerror(const char *s);

typedef struct {
    char name[64];
    int value;
    int is_char; /* 0 = int, 1 = char */
} Symbol;

Symbol symtab[256];
int sym_count = 0;

int find_symbol(const char *name) {
    for (int i = 0; i < sym_count; i++) {
        if (strcmp(symtab[i].name, name) == 0) return i;
    }
    return -1;
}

void add_symbol(const char *name, int value, int is_char) {
    if (find_symbol(name) != -1) {
        fprintf(stderr, "LINE %d: Error (Variable already declared :()\n", yylineno);
        return;
    }
    strcpy(symtab[sym_count].name, name);
    symtab[sym_count].value = value;
    symtab[sym_count].is_char = is_char;
    sym_count++;
}
%}

%union {
    int num;
    char *id;
    struct {
        int val;
        int is_char;
    } expr;
}

%token INT CHAR PRINT
%token <num> NUMBER CHAR_LITERAL
%token <id> ID
%type <expr> expr

%left '+' '-'
%left '*' '/'
%right UMINUS

%%

program:
    /* empty */
    | program stmt
    ;

stmt:
    INT ID ';'                  { add_symbol($2, 0, 0); free($2); }
    | INT ID '=' expr ';'       { add_symbol($2, $4.val, 0); free($2); }
    | CHAR ID ';'                 { add_symbol($2, 0, 1); free($2); }
    | CHAR ID '=' expr ';'      { add_symbol($2, $4.val, 1); free($2); }
    | ID '=' expr ';'           {
                                    int idx = find_symbol($1);
                                    if (idx == -1) {
                                        fprintf(stderr, "LINE %d: Error (Undeclared variable :()\n", yylineno);
                                    } else {
                                        symtab[idx].value = $3.val;
                                    }
                                    free($1);
                                }
    | PRINT '(' expr ')' ';'    {
                                    if ($3.is_char) {
                                        printf("%c\n", (char)$3.val);
                                    } else {
                                        printf("%d\n", $3.val);
                                    }
                                }
    | error ';'                 { yyerrok; }
    ;

expr:
    NUMBER                      { $$.val = $1; $$.is_char = 0; }
    | CHAR_LITERAL              { $$.val = $1; $$.is_char = 1; }
    | ID                        {
                                    int idx = find_symbol($1);
                                    if (idx == -1) {
                                        fprintf(stderr, "LINE %d: Error (Undeclared variable :()\n", yylineno);
                                        $$.val = 0;
                                        $$.is_char = 0;
                                    } else {
                                        $$.val = symtab[idx].value;
                                        $$.is_char = symtab[idx].is_char;
                                    }
                                    free($1);
                                }
    | expr '+' expr             { $$.val = $1.val + $3.val; $$.is_char = 0; }
    | expr '-' expr             { $$.val = $1.val - $3.val; $$.is_char = 0; }
    | expr '*' expr             { $$.val = $1.val * $3.val; $$.is_char = 0; }
    | expr '/' expr             {
                                    if ($3.val == 0) {
                                        fprintf(stderr, "LINE %d: Error (Division by zero :()\n", yylineno);
                                        $$.val = 0;
                                    } else {
                                        $$.val = $1.val / $3.val;
                                    }
                                    $$.is_char = 0;
                                }
    | '-' expr %prec UMINUS     { $$.val = -$2.val; $$.is_char = 0; }
    | '(' expr ')'              { $$ = $2; }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "LINE %d: Error :( (%s)\n", yylineno, s);
}

int main(void) {
    printf("Welcome to my C eez v 0.0.1 :3\n\n");
    yyparse();
    return 0;
}