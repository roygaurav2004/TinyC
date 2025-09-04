%{
    #include"y.tab.h"
    #include<string.h>
    #include<stdlib.h>
    #include<stdio.h>
%}

%option yylineno

%x COMMENT_SINGLE
%x COMMENT_MULTI

SPACE           [ \t\n]+

/* Identifiers */
NON_DIGIT       [a-zA-Z_]
DIGIT           [0-9]
IDENTIFIER      {NON_DIGIT}({DIGIT}|{NON_DIGIT})*

/* Constants */
INTEGER_CONST   {DIGIT}+
ESCAPE_SEQ      \\['"?\\abfnrtv]
C_CHAR          [^("\'"|"\\"|"\n")]|{ESCAPE_SEQ}
C_CHAR_SEQ      {C_CHAR}+
CHAR_CONST      "'"{C_CHAR_SEQ}"'"
DIGIT_SEQ       {DIGIT}+|{CHAR_CONST}
SIGN            [+-]
FRAC_CONST      {DIGIT_SEQ}?"."{DIGIT_SEQ}|{DIGIT_SEQ}"."
EXPO_PART       ("e"|"E"){SIGN}?{DIGIT_SEQ}
FLOATING_CONST  {FRAC_CONST}{EXPO_PART}?|{DIGIT_SEQ}{EXPO_PART}

CONSTANT        {INTEGER_CONST}|{FLOATING_CONST}|{CHAR_CONST}

/* String Literals */
S_CHAR          [^\"\\\n]|{ESCAPE_SEQ}
S_CHAR_SEQ      {S_CHAR}+
STRING_LITERAL  [\"]{S_CHAR_SEQ}?[\"]



%%

"auto"                          { return AUTO; }
"break"                         { return BREAK; }
"case"                          { return CASE; }
"char"                          { return CHAR; }
"const"                         { return CONST; }
"continue"                      { return CONTINUE; }
"default"                       { return DEFAULT; }
"do"                            { return DO; }
"double"                        { return DOUBLE; }
"else"                          { return ELSE; }
"enum"                          { return ENUM; }             
"extern"                        { return EXTERN; }
"float"                         { return FLOAT; }
"for"                           { return FOR; }
"goto"                          { return GOTO; }
"if"                            { return IF; }
"inline"                        { return INLINE; }
"int"                           { return INT; }
"long"                          { return LONG; }
"register"                      { return REGISTER; }
"restrict"                      { return RESTRICT; }
"return"                        { return RETURN; }
"short"                         { return SHORT; }
"signed"                        { return SIGNED; }
"sizeof"                        { return SIZEOF; }
"static"                        { return STATIC; }
"struct"                        { return STRUCT; }
"switch"                        { return SWITCH; }
"typedef"                       { return TYPEDEF; }
"union"                         { return UNION; }
"unsigned"                      { return UNSIGNED; }
"void"                          { return VOID; }
"volatile"                      { return VOLATILE; }
"while"                         { return WHILE; }
"_Bool"                         { return BOOL; }
"_Complex"                      { return COMPLEX; }
"_Imaginary"                    { return IMAGINARY; }

{IDENTIFIER}                    { yylval.strval = strdup(yytext); return IDENTIFIER; }
{INTEGER_CONST}                 { yylval.intval= atoi(yytext); return INTEGER_CONST; }
{FLOATING_CONST}                { yylval.intval = atof(yytext); return FLOATING_CONST; }
{CHAR_CONST}                    { yylval.charval = yytext[0]; return CHAR_CONST; }
{STRING_LITERAL}                { yylval.strval = strdup(yytext); return STRING_LITERAL; }
{SPACE}                         { ; }

"//"                            { BEGIN(COMMENT_SINGLE); }
<COMMENT_SINGLE>.               { ; }
<COMMENT_SINGLE>\n              { BEGIN(INITIAL); }
<COMMENT_SINGLE><<EOF>>         { BEGIN(INITIAL); }

"/*"                            { BEGIN(COMMENT_MULTI); }
<COMMENT_MULTI>"*/"             { BEGIN(INITIAL); }
<COMMENT_MULTI>.                { ; }
<COMMENT_MULTI>\n               { ; }
"["                             { return SQUARE_BRACE_OPEN; }
"]"                             { return SQUARE_BRACE_CLOSE; }
"("                             { return PARENTHESIS_OPEN; }
")"                             { return PARENTHESIS_CLOSE; }
"{"                             { return CURLY_BRACE_OPEN; }
"}"                             { return CURLY_BRACE_CLOSE; }
"."                             { return DOT; }
"->"                            { return ARROW; }
"++"                            { return INCREMENT; }
"--"                            { return DECREMENT; }
"&"                             { return BITWISE_AND; }
"*"                             { return MULTIPLY; }
"+"                             { return ADD; }
"-"                             { return SUBTRACT; }
"~"                             { return BITWISE_NOR; }
"!"                             { return NOT; }
"/"                             { return DIVIDE; }
"%"                             { return MODULO; }
"<<"                            { return LSHIFT; }
">>"                            { return RSHIFT; }
"<"                             { return LESS_THAN; }
">"                             { return GREATER_THAN; }
"<="                            { return LESS_THAN_EQUAL; }
">="                            { return GREATER_THAN_EQUAL; }
"=="                            { return EQUAL; }
"!="                            { return NOT_EQUAL; }
"^"                             { return BITWISE_XOR; }
"|"                             { return BITWISE_OR; }
"&&"                            { return LOGICAL_AND; }
"||"                            { return LOGICAL_OR; }
"?"                             { return QUESTION_MARK; }
":"                             { return COLON; }
";"                             { return SEMICOLON; }
"..."                           { return ELLIPSIS; }
"="                             { return ASSIGN; }
"*="                            { return MULTIPLY_ASSIGN; }
"/="                            { return DIVIDE_ASSIGN; }
"%="                            { return MODULO_ASSIGN; }
"+="                            { return ADD_ASSIGN; }
"-="                            { return SUBTRACT_ASSIGN; }
"<<="                           { return LSHIFT_ASSIGN; }
">>="                           { return RSHIFT_ASSIGN; }
"&="                            { return AND_ASSIGN; }
"^="                            { return XOR_ASSIGN; }
"|="                            { return OR_ASSIGN; }
","                             { return COMMA; }
"#"                             { return HASH; }

%%