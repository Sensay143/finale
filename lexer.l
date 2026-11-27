%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h"
%}

%option noyywrap
%option yylineno

%%

"int"                   { return INT; }
"char"                  { return CHAR; }
"print"                 { return PRINT; }

'[^'\n]'                { yylval.num = (int)yytext[1]; return CHAR_LITERAL; }
[0-9]+                  { yylval.num = atoi(yytext); return NUMBER; }
[a-zA-Z_][a-zA-Z0-9_]*  { yylval.id = strdup(yytext); return ID; }

[+\-*/=();]             { return yytext[0]; }
[ \t\r\n]+              { /* ignore whitespace */ }
.                       { fprintf(stderr, "LINE %d: Error (Unexpected character '%s')\n", yylineno, yytext); }

%%
