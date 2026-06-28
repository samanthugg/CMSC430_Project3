/* CMSC 430 6380 Compiler Theory and Design */
/* Project 3 */
/* Samantha Green */
/* Parser with complete language interpretation */


%{
#include <iostream>
#include <cmath>
#include <string>
#include <vector>
#include <map>

using namespace std;

#include "values.h"
#include "listing.h"
#include "symbols.h"

int yylex();
void yyerror(const char* message);
double extract_element(CharPtr list_name, double subscript);

Symbols<double> scalars;
Symbols<vector<double>*> lists;
double result;

// Global array for command line parameters
double* params;
int current_param = 0;
%}

%define parse.error verbose

%union {
    CharPtr iden;
    Operators oper;
    double value;
    vector<double>* list;
}

%token <iden> IDENTIFIER
%token <value> INT_LITERAL CHAR_LITERAL REAL_LITERAL
%token <oper> ADDOP MULOP ANDOP RELOP OROP NOTOP EXPOP
%token NEGOP ARROW
%token BEGIN_ CASE CHARACTER ELSE ELSIF END ENDFOLD ENDIF ENDSWITCH FOLD FUNCTION 
       IF INTEGER IS LEFT LIST OF OTHERS REAL RETURNS RIGHT SWITCH THEN WHEN

%type <value> body statement_ statement cases case expression term factor primary
              condition relation elsifs
%type <list> list expressions
%type <oper> operator
%type <value> direction

%left OROP
%left ANDOP
%left NOTOP
%left RELOP

%%

function:   
    function_header optional_variables body ';' {result = $3;} ;
    
function_header:    
    FUNCTION IDENTIFIER optional_parameters RETURNS type ';' ;

optional_parameters:
    parameters |
    %empty ;

parameters:
    parameters ',' parameter |
    parameter ;

parameter:
    IDENTIFIER ':' type { scalars.insert($1, params[current_param++]); } ;

type:
    INTEGER | CHARACTER | REAL ;
    
optional_variables:
    optional_variables variable |
    %empty ;

variable:   
    IDENTIFIER ':' type IS statement ';' {scalars.insert($1, $5);} |
    IDENTIFIER ':' LIST OF type IS list ';' {lists.insert($1, $7);} ;

/* UPDATED: Support for both list literals and list variables */
list:
    '(' expressions ')' {$$ = $2;} |
    IDENTIFIER {
        if (!lists.find($1, $$)) 
            appendError(UNDECLARED, $1);
    } ;

expressions:
    expressions ',' expression {$1->push_back($3); $$ = $1;} | 
    expression {$$ = new vector<double>(); $$->push_back($1);}

body:
    BEGIN_ statement_ END {$$ = $2;} ;

statement_:
    statement ';' |
    error ';' {$$ = 0;} ;
    
statement:
    expression |
    WHEN condition ',' expression ':' expression {$$ = $2 ? $4 : $6;} |
    IF condition THEN statement ';' elsifs ELSE statement ';' ENDIF 
        {$$ = $2 ? $4 : (isnan($6) ? $8 : $6);} |
    SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH
        {$$ = !isnan($4) ? $4 : $7;} |
    FOLD direction operator list ENDFOLD {$$ = evaluateFold($2, $3, $4);} ;

elsifs:
    elsifs ELSIF condition THEN statement ';' {$$ = !isnan($1) ? $1 : ($3 ? $5 : NAN);} |
    %empty {$$ = NAN;} ;

direction:
    LEFT {$$ = LEFT_FOLD;} |
    RIGHT {$$ = RIGHT_FOLD;} ;

operator:
    ADDOP | MULOP ;

cases:
    cases case {$$ = !isnan($1) ? $1 : $2;} |
    %empty {$$ = NAN;} ;
    
case:
    CASE INT_LITERAL ARROW statement ';' {$$ = $<value>-2 == $2 ? $4 : NAN;} ; 

condition:
    condition ANDOP relation {$$ = $1 && $3;} |
    condition OROP relation {$$ = $1 || $3;} |
    NOTOP relation {$$ = !$2;} |
    relation ;

relation:
    '(' condition ')' {$$ = $2;} |
    expression RELOP expression {$$ = evaluateRelational($1, $2, $3);} ;

expression:
    expression ADDOP term {$$ = evaluateArithmetic($1, $2, $3);} |
    term ;

term:
    term MULOP factor {$$ = evaluateArithmetic($1, $2, $3);}  |
    factor ;

factor:
    primary EXPOP factor {$$ = evaluateArithmetic($1, $2, $3);} |
    primary ;

primary:
    '(' expression ')' {$$ = $2;} |
    NEGOP primary {$$ = -$2;} |
    INT_LITERAL | 
    REAL_LITERAL |
    CHAR_LITERAL |
    IDENTIFIER '(' expression ')' {$$ = extract_element($1, $3); } |
    IDENTIFIER {if (!scalars.find($1, $$)) appendError(UNDECLARED, $1);} ;

%%

void yyerror(const char* message) {
    appendError(SYNTAX, message);
}

double extract_element(CharPtr list_name, double subscript) {
    vector<double>* list;
    if (lists.find(list_name, list))
        return (*list)[subscript];
    appendError(UNDECLARED, list_name);
    return NAN;
}

int main(int argc, char *argv[]) {
    params = new double[argc];
    for (int i = 1; i < argc; i++) {
        params[i-1] = atof(argv[i]);
    }
    
    firstLine();
    yyparse();
    if (lastLine() == 0)
        cout << "Result = " << result << endl;
    return 0;
}