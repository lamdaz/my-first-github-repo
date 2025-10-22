%option noyywrap yylineno nodefault

%{
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include "banglish.tab.h"

static char *unescape_string(const char *text);
%}

WHITESPACE    [ \t\r]+
IDENT         [A-Za-z_][A-Za-z0-9_]*
NUMBER        [0-9]+(\.[0-9]+)?
STRING        \"([^\\\n]|\\.)*\"
COMMENT       \#[^\n]*

%%
{WHITESPACE}        { /* skip */ }
{COMMENT}           { /* skip */ }
"likho"            { return PRINT; }
{NUMBER}            { yylval.num = atof(yytext); return NUMBER; }
{STRING}            { yylval.str = unescape_string(yytext); return STRING; }
{IDENT}             { yylval.str = strdup(yytext); return IDENTIFIER; }
\n+                 { return NEWLINE; }
.                   { return yytext[0]; }
%%

static char from_escape(char c) {
    switch (c) {
        case 'n': return '\n';
        case 't': return '\t';
        case 'r': return '\r';
        case '"': return '"';
        case '\\': return '\\';
        default: return c;
    }
}

static char *unescape_string(const char *text) {
    size_t length = strlen(text);
    if (length < 2) {
        return strdup("");
    }
    char *result = (char *)malloc(length - 1);
    if (!result) {
        fprintf(stderr, "Memory allocation failed while parsing string literal\n");
        return strdup("");
    }
    size_t write_index = 0;
    for (size_t read_index = 1; read_index < length - 1; ++read_index) {
        char current = text[read_index];
        if (current == '\\' && read_index + 1 < length - 1) {
            ++read_index;
            current = from_escape(text[read_index]);
        }
        result[write_index++] = current;
    }
    result[write_index] = '\0';
    return result;
}
