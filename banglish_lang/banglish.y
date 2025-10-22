%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex(void);
extern int yylineno;
void yyerror(const char *s);

#include "value.h"

typedef struct Variable {
    char *name;
    Value value;
    struct Variable *next;
} Variable;

static Variable *symbol_table = NULL;

static Variable *find_variable(const char *name);
static void set_variable(const char *name, Value value);
static Value get_variable(const char *name);
static void print_value(Value value);
static Value make_number(double number);
static Value make_string(const char *text);
static Value copy_value(Value value);
static void free_value(Value value);
static Value add_values(Value left, Value right);
static Value subtract_values(Value left, Value right);
static Value multiply_values(Value left, Value right);
static Value divide_values(Value left, Value right);
static Value negate_value(Value value);
%}

%define parse.error verbose

%union {
    double num;
    char *str;
    Value value;
}

%token <str> IDENTIFIER
%token <num> NUMBER
%token <str> STRING
%token PRINT
%token NEWLINE

%type <value> expression

%left '+' '-'
%left '*' '/'
%right UMINUS

%%
program
    : /* empty */
    | program NEWLINE
    | program simple_statement NEWLINE
    ;

simple_statement
    : PRINT expression
      {
          print_value($2);
          free_value($2);
      }
    | IDENTIFIER '=' expression
      {
          set_variable($1, $3);
          free($1);
          free_value($3);
      }
    ;

expression
    : NUMBER
      {
          $$ = make_number($1);
      }
    | STRING
      {
          $$ = make_string($1);
          free($1);
      }
    | IDENTIFIER
      {
          $$ = get_variable($1);
          free($1);
      }
    | expression '+' expression
      {
          $$ = add_values($1, $3);
      }
    | expression '-' expression
      {
          $$ = subtract_values($1, $3);
      }
    | expression '*' expression
      {
          $$ = multiply_values($1, $3);
      }
    | expression '/' expression
      {
          $$ = divide_values($1, $3);
      }
    | '-' expression %prec UMINUS
      {
          $$ = negate_value($2);
      }
    | '(' expression ')'
      {
          $$ = $2;
      }
    ;

%%

static Variable *find_variable(const char *name) {
    for (Variable *var = symbol_table; var != NULL; var = var->next) {
        if (strcmp(var->name, name) == 0) {
            return var;
        }
    }
    return NULL;
}

static void set_variable(const char *name, Value value) {
    Variable *var = find_variable(name);
    if (var) {
        free_value(var->value);
        var->value = copy_value(value);
        return;
    }

    var = (Variable *)malloc(sizeof(Variable));
    if (!var) {
        fprintf(stderr, "Memory allocation failed for variable '%s'\n", name);
        return;
    }
    var->name = strdup(name);
    var->value = copy_value(value);
    var->next = symbol_table;
    symbol_table = var;
}

static Value get_variable(const char *name) {
    Variable *var = find_variable(name);
    if (!var) {
        fprintf(stderr, "Line %d: undefined variable '%s'\n", yylineno, name);
        return make_number(0.0);
    }
    return copy_value(var->value);
}

static void print_value(Value value) {
    switch (value.type) {
        case VALUE_NUMBER:
            printf("%g\n", value.number);
            break;
        case VALUE_STRING:
            printf("%s\n", value.string);
            break;
    }
}

static Value make_number(double number) {
    Value value;
    value.type = VALUE_NUMBER;
    value.number = number;
    value.string = NULL;
    return value;
}

static Value make_string(const char *text) {
    Value value;
    value.type = VALUE_STRING;
    value.number = 0.0;
    value.string = strdup(text ? text : "");
    if (!value.string) {
        fprintf(stderr, "Memory allocation failed while creating string value\n");
    }
    return value;
}

static Value copy_value(Value value) {
    if (value.type == VALUE_STRING && value.string) {
        return make_string(value.string);
    }
    return make_number(value.number);
}

static void free_value(Value value) {
    if (value.type == VALUE_STRING && value.string) {
        free(value.string);
    }
}

static Value add_values(Value left, Value right) {
    Value result;
    if (left.type == VALUE_NUMBER && right.type == VALUE_NUMBER) {
        result = make_number(left.number + right.number);
    } else if (left.type == VALUE_STRING && right.type == VALUE_STRING) {
        size_t len = strlen(left.string) + strlen(right.string) + 1;
        char *buffer = (char *)malloc(len);
        if (!buffer) {
            fprintf(stderr, "Memory allocation failed while concatenating strings\n");
            result = make_string("");
        } else {
            strcpy(buffer, left.string);
            strcat(buffer, right.string);
            result = make_string(buffer);
            free(buffer);
        }
    } else {
        fprintf(stderr, "Line %d: cannot add values of different types\n", yylineno);
        result = make_number(0.0);
    }
    free_value(left);
    free_value(right);
    return result;
}

static Value subtract_values(Value left, Value right) {
    Value result;
    if (left.type == VALUE_NUMBER && right.type == VALUE_NUMBER) {
        result = make_number(left.number - right.number);
    } else {
        fprintf(stderr, "Line %d: subtraction is only supported for numbers\n", yylineno);
        result = make_number(0.0);
    }
    free_value(left);
    free_value(right);
    return result;
}

static Value multiply_values(Value left, Value right) {
    Value result;
    if (left.type == VALUE_NUMBER && right.type == VALUE_NUMBER) {
        result = make_number(left.number * right.number);
    } else {
        fprintf(stderr, "Line %d: multiplication is only supported for numbers\n", yylineno);
        result = make_number(0.0);
    }
    free_value(left);
    free_value(right);
    return result;
}

static Value divide_values(Value left, Value right) {
    Value result;
    if (left.type == VALUE_NUMBER && right.type == VALUE_NUMBER) {
        if (right.number == 0.0) {
            fprintf(stderr, "Line %d: division by zero\n", yylineno);
            result = make_number(0.0);
        } else {
            result = make_number(left.number / right.number);
        }
    } else {
        fprintf(stderr, "Line %d: division is only supported for numbers\n", yylineno);
        result = make_number(0.0);
    }
    free_value(left);
    free_value(right);
    return result;
}

static Value negate_value(Value value) {
    Value result;
    if (value.type == VALUE_NUMBER) {
        result = make_number(-value.number);
    } else {
        fprintf(stderr, "Line %d: unary minus is only supported for numbers\n", yylineno);
        result = make_number(0.0);
    }
    free_value(value);
    return result;
}

void yyerror(const char *s) {
    fprintf(stderr, "Line %d: %s\n", yylineno, s);
}
