%{
    #include<bits/stdc++.h>
    using namespace std;
    #define keyword 1
    #define identifier 2
    #define constant 3
    #define string_literal 4
    #define punctuator 5
    #define multi_line_comment 6
    #define single_line_comment 7
%}

/* pattern definitions */

/* Keywords */
KEYWORD "auto"|"break"|"case"|"char"|"const"|"continue"|"default"|"do"|"double"|"else"|"enum"|"extern"|"float"|"for"|"goto"|"if"|"inline"|"int"|"long"|"register"|"restrict"|"return"|"short"|"signed"|"sizeof"|"static"|"struct"|"switch"|"typedef"|"union"|"unsigned"|"void"|"volatile"|"while"|"_Bool"|"_Complex"|"_Imaginary"

/* Space */
SPACE [ \t\n]+

/* Identifiers */
NON_DIGIT [a-zA-Z_]
DIGIT     [0-9]
IDENTIFIER {NON_DIGIT}({DIGIT}|{NON_DIGIT})*

/* Constants */
INTEGER_CONST {DIGIT}+
ESCAPE_SEQ "\'"|"\""|"\?"|"\\"|"\a"|"\b"|"\f"|"\n"|"\r"|"\t"|"\v"
C_CHAR [^("\'"|"\\"|"\n")]|{ESCAPE_SEQ}
C_CHAR_SEQ {C_CHAR}+
CHAR_CONST "'"{C_CHAR_SEQ}"'"
DIGIT_SEQ {DIGIT}+|{CHAR_CONST}
SIGN [+-]
FRAC_CONST {DIGIT_SEQ}?"."{DIGIT_SEQ}|{DIGIT_SEQ}"."
EXPO_PART ("e"|"E"){SIGN}?{DIGIT_SEQ}
FLOATING_CONST {FRAC_CONST}{EXPO_PART}?|{DIGIT_SEQ}{EXPO_PART}
CONSTANT {INTEGER_CONST}|{FLOATING_CONST}|{CHAR_CONST}

/* String Literals */
S_CHAR [^\"\\\n]|{ESCAPE_SEQ}
S_CHAR_SEQ {S_CHAR}+
STRING_LITERAL [\"]{S_CHAR_SEQ}?[\"]

/* Punctuators */
PUNCTUATOR  "["|"]"|"("|")"|"{"|"}"|"."|"->"|"++"|"--"|"&"|"*"|"+"|"-"|"~"|"!"|"/"|"%"|"<<"|">>"|"<"|">"|"<="|">="|"=="|"!="|"^"|"|"|"&&"|"||"|"?"|":"|";"|"..."|"="|"*="|"/="|"%="|"+="|"-="|"<<="|">>="|"&="|"^="|"|="|","|"#"

/* Comments */
COMMENT_INNER    [^*]|[*][^/]
COMMENT_MULTI    "/*"{COMMENT_INNER}*"*/"
COMMENT_SINGLE   "//"[^\n]*\n


%%

{SPACE} { }
{KEYWORD} {return keyword;}
{IDENTIFIER} {return identifier;}
{CONSTANT} {return constant;}
{STRING_LITERAL} {return string_literal;}
{PUNCTUATOR} {return punctuator;}
{COMMENT_MULTI} {return multi_line_comment;}
{COMMENT_SINGLE} {return single_line_comment;}

%%