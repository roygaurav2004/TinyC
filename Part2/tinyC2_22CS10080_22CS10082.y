%{
      #include <bits/stdc++.h>
      using namespace std;
      extern int yylex();
      void yyerror(char *s);
      extern char* yytext;
      extern int yylineno;

      class parsetree{
            public:
            char* data;
            char* content;
            vector<parsetree*> children;
            parsetree(char* d, char* con="", vector<parsetree*> ch = {}) : data(d), children(ch),content(con) {}
      };

      void* createNode(char* data, char* content="",vector<parsetree*> ch={}) {
            return new parsetree(data, content, ch);
      }

      void printTree(parsetree* root, int level);

      parsetree* head = NULL;
%}

%union {
    int intval;
    float floatval;
    char charval;
    char* strval;
    void* treenode;
    
}

%token AUTO BREAK CASE CHAR CONST CONTINUE DEFAULT DO DOUBLE ELSE ENUM EXTERN FLOAT FOR GOTO IF INLINE INT LONG REGISTER RESTRICT RETURN SHORT SIGNED SIZEOF STATIC STRUCT SWITCH TYPEDEF UNION UNSIGNED VOID VOLATILE WHILE BOOL COMPLEX IMAGINARY

%token SQUARE_BRACE_OPEN SQUARE_BRACE_CLOSE PARENTHESIS_OPEN PARENTHESIS_CLOSE CURLY_BRACE_OPEN CURLY_BRACE_CLOSE 
%token DOT ARROW INCREMENT DECREMENT BITWISE_AND MULTIPLY ADD SUBTRACT BITWISE_NOR NOT DIVIDE MODULO 
%token LSHIFT RSHIFT LESS_THAN GREATER_THAN LESS_THAN_EQUAL GREATER_THAN_EQUAL EQUAL NOT_EQUAL BITWISE_XOR BITWISE_OR 
%token LOGICAL_AND LOGICAL_OR QUESTION_MARK COLON SEMICOLON ELLIPSIS 
%token ASSIGN MULTIPLY_ASSIGN DIVIDE_ASSIGN MODULO_ASSIGN ADD_ASSIGN SUBTRACT_ASSIGN LSHIFT_ASSIGN RSHIFT_ASSIGN AND_ASSIGN XOR_ASSIGN OR_ASSIGN COMMA HASH

%token <strval> IDENTIFIER
%token <intval> INTEGER_CONST
%token <floatval> FLOATING_CONST
%token <charval> CHAR_CONST
%token <strval> STRING_LITERAL

%type <treenode> primary_expression constant postfix_expression argument_expression_list_opt argument_expression_list unary_expression unary_operator cast_expression multiplicative_expression additive_expression shift_expression relational_expression equality_expression and_expression exclusive_or_expression inclusive_or_expression logical_and_expression logical_or_expression conditional_expression assignment_expression assignment_operator expression constant_expression declaration declaration_specifiers init_declarator_list_opt declaration_specifiers_opt init_declarator_list init_declarator storage_class_specifier type_specifier specifier_qualifier_list specifier_qualifier_list_opt enum_specifier identifier_opt enumerator_list enumerator type_qualifier function_specifier declarator pointer_opt direct_declarator pointer type_qualifier_list_opt assignment_expression_opt identifier_list_opt type_qualifier_list parameter_type_list parameter_list parameter_declaration identifier_list type_name initializer initializer_list designation_opt designation designator_list designator statement labeled_statement compound_statement block_item_list_opt block_item_list block_item expression_statement expression_opt selection_statement iteration_statement jump_statement translation_unit external_declaration function_definition declaration_list_opt declaration_list unit

%nonassoc PARENTHESIS_CLOSE
%nonassoc ELSE

%start unit

%%

primary_expression: IDENTIFIER
                        {     
                              void* temp = createNode("Identifier", $1);
                              $$ = createNode("Primary Expression", "",{(parsetree*)temp});}
                  | constant
                        {     $$ = createNode("Primary Expression", "",{(parsetree*)$1});
                              }
                  | STRING_LITERAL
                        {     void *temp= createNode("String Literal", $1);
                              $$ = createNode("Primary Expression", "",{(parsetree*)temp});
                              }
                  | PARENTHESIS_OPEN expression PARENTHESIS_CLOSE
                        { 
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Primary Expression", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                        }
                  ;

constant: INTEGER_CONST
             { $$ = createNode("INTEGER_CONST", strdup(to_string($1).c_str()));}
        | FLOATING_CONST
              {   $$ = createNode("FLOATING_CONST", strdup(to_string($1).c_str()));}
        | CHAR_CONST
              {   $$ = createNode("CHAR_CONST", strdup(to_string($1).c_str()));}
        ;

postfix_expression: primary_expression
                        {     $$ = createNode("Postfix Expression", "",{(parsetree*)$1});  }
                  | postfix_expression SQUARE_BRACE_OPEN expression SQUARE_BRACE_CLOSE
                        {     
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp2});
                        }
                  | postfix_expression PARENTHESIS_OPEN argument_expression_list_opt PARENTHESIS_CLOSE
                        { 
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp2});
                         }
                  | postfix_expression DOT IDENTIFIER
                        {
                              void* temp1 = createNode("Dot Identifier",".");
                              void* temp2 = createNode("Identifier", $3);
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)temp2});
                        }
                  | postfix_expression ARROW IDENTIFIER
                        { 
                              void* temp1 = createNode("Arrow Identifier","->");
                              void* temp2 = createNode("Identifier", $3);
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)temp2});
                        }
                  | postfix_expression INCREMENT
                        { 
                              void* temp1 = createNode("Increment","++");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1});
                        }
                  | postfix_expression DECREMENT
                        { 
                              void* temp1 = createNode("Decrement","--");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)$1,(parsetree*)temp1});
                        }
                  | PARENTHESIS_OPEN type_name PARENTHESIS_CLOSE CURLY_BRACE_OPEN initializer_list CURLY_BRACE_CLOSE
                        { 
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              void* temp3 = createNode("Curly Brace Open","{");
                              void* temp4 = createNode("Curly Brace Close","}");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp4});
                        }
                  | PARENTHESIS_OPEN type_name PARENTHESIS_CLOSE CURLY_BRACE_OPEN initializer_list COMMA CURLY_BRACE_CLOSE
                        { 
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              void* temp3 = createNode("Curly Brace Open","{");
                              void* temp4 = createNode("Comma",",");
                              void* temp5 = createNode("Curly Brace Close","}");
                              $$ = createNode("Postfix Expression", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp4,(parsetree*)temp5});
                         }
                  ;

argument_expression_list_opt: argument_expression_list
                                  { 
                                          $$ = createNode("Argument Expression List", "",{(parsetree*)$1});
                                  }
                            |
                                  { 
                                          $$ = createNode("Argument Expression List", "epsilon");
                                  }
                            ;

argument_expression_list: assignment_expression
                              {
                                    $$ = createNode("Argument Expression List", "",{(parsetree*)$1});
                              }
                        | argument_expression_list COMMA assignment_expression
                              { 
                                    void* temp = createNode("Comma",",");
                                    $$ = createNode("Argument Expression List", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                              }
                        ;

unary_expression: postfix_expression
                      {
                              $$ = createNode("Unary Expression", "",{(parsetree*)$1});
                      }
                | INCREMENT unary_expression
                      {
                              void* temp = createNode("Increment","++");
                              $$ = createNode("Unary Expression", "",{(parsetree*)temp,(parsetree*)$2});
                      }
                | DECREMENT unary_expression
                      {
                              void* temp = createNode("Decrement","--");
                              $$ = createNode("Unary Expression", "",{(parsetree*)temp,(parsetree*)$2});
                      }
                | unary_operator cast_expression
                      {
                              $$ = createNode("Unary Expression", "",{(parsetree*)$1,(parsetree*)$2});
                      }
                | SIZEOF unary_expression
                      {
                              void* temp = createNode("Sizeof","sizeof");
                              $$ = createNode("Unary Expression", "",{(parsetree*)temp,(parsetree*)$2});
                      }
                | SIZEOF PARENTHESIS_OPEN type_name PARENTHESIS_CLOSE
                      {
                              void* temp1 = createNode("Sizeof","sizeof");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Parenthesis Close",")");
                              $$ = createNode("Unary Expression", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3});
                      }
                ;

unary_operator: BITWISE_AND
                    {
                              void* temp = createNode("Bitwise And","&");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              | MULTIPLY
                    {
                              void* temp = createNode("Multiply","*");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              | ADD
                    {
                              void* temp = createNode("Add","+");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              | SUBTRACT
                    {
                              void* temp = createNode("Subtract","-");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              | BITWISE_NOR
                    {
                              void* temp = createNode("Bitwise Nor","~");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              | NOT
                    {
                              void* temp = createNode("Not","!");
                              $$ = createNode("Unary Operator", "",{(parsetree*)temp});
                    }
              ;

cast_expression: unary_expression
                     {
                              $$ = createNode("Cast Expression", "",{(parsetree*)$1});
                     }
               | PARENTHESIS_OPEN type_name PARENTHESIS_CLOSE cast_expression
                     {
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Cast Expression", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)$4});
                     }
               ;

multiplicative_expression: cast_expression
                               {
                                          $$ = createNode("Multiplicative Expression", "",{(parsetree*)$1});
                               }
                         | multiplicative_expression MULTIPLY cast_expression
                               {
                                          void* temp = createNode("Multiply","*");
                                          $$ = createNode("Multiplicative Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                               }
                         | multiplicative_expression DIVIDE cast_expression
                               {
                                          void* temp = createNode("Divide","/");
                                          $$ = createNode("Multiplicative Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                               }
                         | multiplicative_expression MODULO cast_expression
                               {    
                                          void* temp = createNode("Modulo","%");
                                          $$ = createNode("Multiplicative Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                               }
                         ;

additive_expression: multiplicative_expression
                         {
                              $$ = createNode("Additive Expression", "",{(parsetree*)$1});
                         }
                   | additive_expression ADD multiplicative_expression
                         {
                              void* temp = createNode("Add","+");
                              $$ = createNode("Additive Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                         }
                   | additive_expression SUBTRACT multiplicative_expression
                         {
                              void* temp = createNode("Subtract","-");
                              $$ = createNode("Additive Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                         }
                   ;

shift_expression: additive_expression
                      {
                              $$ = createNode("Shift Expression", "",{(parsetree*)$1});
                      }
                | shift_expression LSHIFT additive_expression
                      {
                              void* temp = createNode("Left Shift","<<");
                              $$ = createNode("Shift Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                      }
                | shift_expression RSHIFT additive_expression
                      {
                              void* temp = createNode("Right Shift",">>");
                              $$ = createNode("Shift Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                      }
                ;

relational_expression: shift_expression
                           {
                                    $$ = createNode("Relational Expression", "",{(parsetree*)$1});
                           }
                     | relational_expression LESS_THAN shift_expression
                           {
                                    void* temp = createNode("Less Than","<");
                                    $$ = createNode("Relational Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                           }
                     | relational_expression GREATER_THAN shift_expression
                           {
                                    void* temp = createNode("Greater Than",">");
                                    $$ = createNode("Relational Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                           }
                     | relational_expression LESS_THAN_EQUAL shift_expression
                           {
                                    void* temp = createNode("Less Than Equal","<=");
                                    $$ = createNode("Relational Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                           }
                     | relational_expression GREATER_THAN_EQUAL shift_expression
                           {
                                    void* temp = createNode("Greater Than Equal",">=");
                                    $$ = createNode("Relational Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                           }
                     ;

equality_expression: relational_expression
                         {
                                    $$ = createNode("Equality Expression", "",{(parsetree*)$1});
                         }
                   | equality_expression EQUAL relational_expression
                          {
                                    void* temp = createNode("Equal","==");
                                    $$ = createNode("Equality Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                          }
                   | equality_expression NOT_EQUAL relational_expression
                          {
                                    void* temp = createNode("Not Equal","!=");
                                    $$ = createNode("Equality Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                          }
                   ;

and_expression: equality_expression
                    {
                              $$ = createNode("AND Expression", "",{(parsetree*)$1});
                    }
              | and_expression BITWISE_AND equality_expression
                    {
                              void* temp = createNode("Bitwise AND","&");
                              $$ = createNode("AND Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                    }
              ;

exclusive_or_expression: and_expression
                             {
                                    $$ = createNode("Exclusive OR Expression", "",{(parsetree*)$1});
                             }
                       | exclusive_or_expression BITWISE_XOR and_expression
                             {
                                    void* temp = createNode("Bitwise XOR","^");
                                    $$ = createNode("Exclusive OR Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                             }
                       ;

inclusive_or_expression: exclusive_or_expression
                             {
                                    $$ = createNode("Inclusive OR Expression", "",{(parsetree*)$1});
                             }
                       | inclusive_or_expression BITWISE_OR exclusive_or_expression
                             {
                                    void* temp = createNode("Bitwise OR","|");
                                    $$ = createNode("Inclusive OR Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                             }
                       ;

logical_and_expression: inclusive_or_expression
                            {
                                    $$ = createNode("Logical AND Expression", "",{(parsetree*)$1});
                            }
                      | logical_and_expression LOGICAL_AND inclusive_or_expression
                            {
                                    void* temp = createNode("Logical AND","&&");
                                    $$ = createNode("Logical AND Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                            }
                      ;

logical_or_expression: logical_and_expression
                           {
                                    $$ = createNode("Logical OR Expression", "",{(parsetree*)$1});
                           }
                     | logical_or_expression LOGICAL_OR logical_and_expression
                           {
                                    void* temp = createNode("Logical OR","||");
                                    $$ = createNode("Logical OR Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                           }
                     ;

conditional_expression: logical_or_expression
                            {
                                    $$ = createNode("Conditional Expression", "",{(parsetree*)$1});
                            }
                      | logical_or_expression QUESTION_MARK expression COLON conditional_expression
                            {
                                    void* temp1 = createNode("Question Mark","?");
                                    void* temp2 = createNode("Colon",":");
                                    $$ = createNode("Conditional Expression", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp2,(parsetree*)$5});
                            }
                      ;

assignment_expression: conditional_expression
                           {
                                    $$ = createNode("Assignment Expression", "",{(parsetree*)$1});
                           }
                     | unary_expression assignment_operator assignment_expression
                           {
                                    $$ = createNode("Assignment Expression", "",{(parsetree*)$1,(parsetree*)$2,(parsetree*)$3});
                           }
                     ;

assignment_operator: ASSIGN
                         {
                                    void* temp = createNode("Assign","=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | MULTIPLY_ASSIGN
                         {
                                    void* temp = createNode("Multiply Assign","*=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | DIVIDE_ASSIGN
                         {     
                                    void* temp = createNode("Divide Assign","/=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | MODULO_ASSIGN
                         {
                                    void* temp = createNode("Modulo Assign","%=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | ADD_ASSIGN
                         {
                                    void* temp = createNode("Add Assign","+=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | SUBTRACT_ASSIGN
                         {
                                    void* temp = createNode("Subtract Assign","-=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | LSHIFT_ASSIGN
                         {
                                    void* temp = createNode("Left Shift Assign","<<=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | RSHIFT_ASSIGN
                         {
                                    void* temp = createNode("Right Shift Assign",">>=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | AND_ASSIGN
                         {
                                    void* temp = createNode("AND Assign","&=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | XOR_ASSIGN
                         {     
                                    void* temp = createNode("XOR Assign","^=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   | OR_ASSIGN
                         {          
                                    void* temp = createNode("OR Assign","|=");
                                    $$ = createNode("Assignment Operator", "",{(parsetree*)temp});
                         }
                   ;

expression: assignment_expression
                {
                        $$ = createNode("Expression", "",{(parsetree*)$1});
                }
          | expression COMMA assignment_expression
                { 
                        void* temp = createNode("Comma",",");
                        $$ = createNode("Expression", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                }
          ;

constant_expression: conditional_expression
                                     { $$ = createNode("Constant Expression", "", {(parsetree*)$1}); }
                           ;

declaration: declaration_specifiers init_declarator_list_opt SEMICOLON
                         { 
                              void* temp = createNode("Semicolon",";");
                              $$ = createNode("Declaration", "",{(parsetree*)$1,(parsetree*)$2,(parsetree*)temp});
                        }
               ;

init_declarator_list_opt: init_declarator_list
                                            { $$ = createNode("Init Declarator List", "", {(parsetree*)$1}); }
                                     |
                                            { $$ = createNode("Init Declarator List", "epsilon"); }
                                     ;

declaration_specifiers: storage_class_specifier declaration_specifiers_opt
                            { 
                              $$ = createNode("Declaration Specifiers", "",{(parsetree*)$1,(parsetree*)$2});
                            }
                      | type_specifier declaration_specifiers_opt
                            { 
                              $$ = createNode("Declaration Specifiers", "",{(parsetree*)$1,(parsetree*)$2});
                             }
                      | type_qualifier declaration_specifiers_opt
                            {
                              $$ = createNode("Declaration Specifiers", "",{(parsetree*)$1,(parsetree*)$2});
                            }
                      | function_specifier declaration_specifiers_opt
                            {
                              $$ = createNode("Declaration Specifiers", "",{(parsetree*)$1,(parsetree*)$2});
                            }
                      ;

declaration_specifiers_opt: declaration_specifiers
                                { $$ = createNode("Declaration Specifiers", "", {(parsetree*)$1}); }
                          |
                                { $$ = createNode("Declaration Specifiers", "epsilon"); }
                          ;

init_declarator_list: init_declarator
                          { $$ = createNode("Init Declarator List", "", {(parsetree*)$1}); }
                    | init_declarator_list COMMA init_declarator
                          { 
                              void* temp = createNode("Comma",",");
                              $$ = createNode("Init Declarator List", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                          }
                    ;

init_declarator: declarator
                     { $$ = createNode("Init Declarator", "", {(parsetree*)$1}); }
               | declarator ASSIGN initializer
                     { 
                              void* temp = createNode("Assign","=");
                              $$ = createNode("Init Declarator", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                     }
               ;

storage_class_specifier: EXTERN
                             {
                              void* temp = createNode("Extern","extern");
                              $$ = createNode("Storage Class Specifier", "",{(parsetree*)temp});
                             }
                       | STATIC
                             {
                              void* temp = createNode("Static","static");
                              $$ = createNode("Storage Class Specifier", "",{(parsetree*)temp});
                             }
                       | AUTO
                             {
                              void* temp = createNode("Auto","auto");
                              $$ = createNode("Storage Class Specifier", "",{(parsetree*)temp});
                             }
                       | REGISTER
                             {
                              void* temp = createNode("Register","register");
                              $$ = createNode("Storage Class Specifier", "",{(parsetree*)temp});
                             }
                       ;

type_specifier: VOID
                    {
                              void* temp = createNode("Void","void");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | CHAR
                    {
                              void* temp = createNode("Char","char");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | SHORT
                    {
                              void* temp = createNode("Short","short");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | INT
                    {
                              void* temp = createNode("Int","int");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | LONG
                    {
                              void* temp = createNode("Long","long");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | FLOAT
                    {
                              void* temp = createNode("Float","float");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | DOUBLE
                    {
                              void* temp = createNode("Double","double");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | SIGNED
                    {
                              void* temp = createNode("Signed","signed");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | UNSIGNED
                    {
                              void* temp = createNode("Unsigned","unsigned");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | BOOL
                    {
                              void* temp = createNode("Bool","_Bool");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | COMPLEX
                    { 
                              void* temp = createNode("Complex","_Complex");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | IMAGINARY
                    {
                              void* temp = createNode("Imaginary","_Imaginary");
                              $$ = createNode("Type Specifier", "",{(parsetree*)temp});
                    }
              | enum_specifier
                    {
                              $$ = createNode("Type Specifier", "",{(parsetree*)$1});
                    }
              ;

specifier_qualifier_list: type_specifier specifier_qualifier_list_opt
                              { $$ = createNode("Specifier Qualifier List", "",{(parsetree*)$1,(parsetree*)$2}); }
                        | type_qualifier specifier_qualifier_list_opt
                              { $$ = createNode("Specifier Qualifier List", "",{(parsetree*)$1,(parsetree*)$2}); }
                        ;

specifier_qualifier_list_opt: specifier_qualifier_list
                                  { $$ = createNode("Specifier Qualifier List", "", {(parsetree*)$1}); }
                            |
                                  { $$ = createNode("Specifier Qualifier List", "epsilon"); }
                            ;

enum_specifier: ENUM identifier_opt CURLY_BRACE_OPEN enumerator_list CURLY_BRACE_CLOSE
                    {
                              void* temp1 = createNode("Enum","enum");
                              void* temp2 = createNode("Curly Brace Open","{");
                              void* temp3 = createNode("Curly Brace Close","}");
                              $$ = createNode("Enum Specifier", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)$4,(parsetree*)temp3});
                    }
              | ENUM identifier_opt CURLY_BRACE_OPEN enumerator_list COMMA CURLY_BRACE_CLOSE
                    {
                              void* temp1 = createNode("Enum","enum");
                              void* temp2 = createNode("Curly Brace Open","{");
                              void* temp3 = createNode("Comma",",");
                              void* temp4 = createNode("Curly Brace Close","}");
                              $$ = createNode("Enum Specifier", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)$4,(parsetree*)temp3,(parsetree*)temp4});
                    }
              | ENUM IDENTIFIER
                    {
                              void* temp1 = createNode("Enum","enum");
                              void* temp2 = createNode("Identifier", $2);
                              $$ = createNode("Enum Specifier", "",{(parsetree*)temp1,(parsetree*)temp2});
                    }
              ;

identifier_opt: IDENTIFIER
                    {
                              $$ = createNode("Identifier", $1);
                    }
              |
                    {
                              $$ = createNode("Identifier", "epsilon");
                    }
              ;

enumerator_list: enumerator
                     {
                              $$ = createNode("Enumerator List", "",{(parsetree*)$1});
                     }
               | enumerator_list COMMA enumerator
                     {
                              void* temp = createNode("Comma",",");
                              $$ = createNode("Enumerator List", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                     }
               ;

enumerator: IDENTIFIER
                {
                              void* temp = createNode("Identifier", $1);
                              $$ = createNode("Enumerator", "",{(parsetree*)temp});
                }
          | IDENTIFIER ASSIGN constant_expression
                {
                              void* temp1 = createNode("Identifier", $1);
                              void* temp2 = createNode("Assign","=");
                              $$ = createNode("Enumerator", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3});
                }
          ;

type_qualifier: CONST
                    {
                              void* temp = createNode("Const","const");
                              $$ = createNode("Type Qualifier", "",{(parsetree*)temp});
                    }
              | RESTRICT
                    {
                              void* temp = createNode("Restrict","restrict");
                              $$ = createNode("Type Qualifier", "",{(parsetree*)temp});
                    }
              | VOLATILE
                    {
                              void* temp = createNode("Volatile","volatile");
                              $$ = createNode("Type Qualifier", "",{(parsetree*)temp});
                    }
              ;

function_specifier: INLINE
                        {
                              void* temp = createNode("Inline","inline");
                              $$ = createNode("Function Specifier", "",{(parsetree*)temp});
                        }
                  ;

declarator: pointer_opt direct_declarator
                {
                              $$ = createNode("Declarator", "",{(parsetree*)$1,(parsetree*)$2});
                }
          ;

pointer_opt: pointer
                 {
                              $$ = createNode("Pointer", "",{(parsetree*)$1});
                 }
           |
                 {
                              $$ = createNode("Pointer", "epsilon");
                 }
           ;

direct_declarator: IDENTIFIER
                       {
                              void* temp = createNode("Identifier", $1);
                              $$ = createNode("Direct Declarator", "",{(parsetree*)temp});
                       }
                 | PARENTHESIS_OPEN declarator PARENTHESIS_CLOSE
                       {
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                       }
                 | direct_declarator SQUARE_BRACE_OPEN type_qualifier_list_opt assignment_expression_opt SQUARE_BRACE_CLOSE
                       {
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)$4,(parsetree*)temp2});
                       }
                 | direct_declarator SQUARE_BRACE_OPEN STATIC type_qualifier_list_opt assignment_expression SQUARE_BRACE_CLOSE
                       {
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              void* temp3 = createNode("Static","static");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)temp3,(parsetree*)$4,(parsetree*)$5,(parsetree*)temp2});
                       }
                 | direct_declarator SQUARE_BRACE_OPEN type_qualifier_list STATIC assignment_expression SQUARE_BRACE_CLOSE
                       {                  
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              void* temp3 = createNode("Static","static");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp2});
                       }
                 | direct_declarator SQUARE_BRACE_OPEN type_qualifier_list_opt MULTIPLY SQUARE_BRACE_CLOSE
                       {            
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              void* temp3 = createNode("Multiply","*");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp3,(parsetree*)temp2});
                       }
                 | direct_declarator PARENTHESIS_OPEN parameter_type_list PARENTHESIS_CLOSE
                       { 
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp2});
                       }
                 | direct_declarator PARENTHESIS_OPEN identifier_list_opt PARENTHESIS_CLOSE
                       {      
                              void* temp1 = createNode("Parenthesis Open","(");
                              void* temp2 = createNode("Parenthesis Close",")");
                              $$ = createNode("Direct Declarator", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)$3,(parsetree*)temp2});
                       }
                 ;

type_qualifier_list_opt: type_qualifier_list
                             { $$ = createNode("Type Qualifier List", "", {(parsetree*)$1}); }
                       |
                             { $$ = createNode("Type Qualifier List", "epsilon"); }
                       ;

assignment_expression_opt: assignment_expression
                               { $$ = createNode("Assignment Expression", "", {(parsetree*)$1}); }
                         |
                               { $$ = createNode("Assignment Expression", "epsilon"); }
                         ;

identifier_list_opt: identifier_list
                         {    
                              $$ = createNode("Identifier List", "", {(parsetree*)$1});
                          }
                   |
                         {    
                              $$ = createNode("Identifier List", "epsilon");
                         }
                   ;

pointer: MULTIPLY type_qualifier_list_opt
             {          
                  void* temp1 = createNode("Multiply","*");
                  $$ = createNode("Pointer", "",{(parsetree*)temp1,(parsetree*)$2});
             }
       | MULTIPLY type_qualifier_list_opt pointer
             {      
                  void* temp1 = createNode("Multiply","*");
                  $$ = createNode("Pointer", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)$3});
             }
       ;

type_qualifier_list: type_qualifier
                         { $$ = createNode("Type Qualifier List", "", {(parsetree*)$1}); }
                   | type_qualifier_list type_qualifier
                         { 
                              void* temp = createNode("Type Qualifier List", "",{(parsetree*)$1,(parsetree*)$2});
                              $$ = createNode("Type Qualifier List", "",{(parsetree*)temp});
                         }
                   ;

parameter_type_list: parameter_list
                         { $$ = createNode("Parameter Type List", "", {(parsetree*)$1}); }
                   | parameter_list COMMA ELLIPSIS
                         { 
                              void* temp1 = createNode("Comma",",");
                              void* temp2 = createNode("Ellipsis","...");
                              $$ = createNode("Parameter Type List", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)temp2});
                         }
                   ;

parameter_list: parameter_declaration
                    {   
                              $$ = createNode("Parameter List", "", {(parsetree*)$1});
                    }
              | parameter_list COMMA parameter_declaration
                    {          
                              void* temp = createNode("Comma",",");
                              $$ = createNode("Parameter List", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3});
                    }
              ;

parameter_declaration: declaration_specifiers declarator
                           {   
                              $$ = createNode("Parameter Declaration", "",{(parsetree*)$1,(parsetree*)$2});
                           }
                     | declaration_specifiers
                           { 
                              $$ = createNode("Parameter Declaration", "",{(parsetree*)$1});
                           }

identifier_list: IDENTIFIER
                     { 
                              void* temp = createNode("Identifier", $1);
                              $$ = createNode("Identifier List", "",{(parsetree*)temp});
                     }
               | identifier_list COMMA IDENTIFIER
                     {          
                              void* temp1 = createNode("Comma",",");
                              void* temp2 = createNode("Identifier", $3);
                              $$ = createNode("Identifier List", "",{(parsetree*)$1,(parsetree*)temp1,(parsetree*)temp2});
                     }
               ;

type_name: specifier_qualifier_list
               {   
                              $$ = createNode("Type Name", "",{(parsetree*)$1});
               }
         ;

initializer: assignment_expression
                 { 
                              $$ = createNode("Initializer", "",{(parsetree*)$1});
                 }
           | CURLY_BRACE_OPEN initializer_list CURLY_BRACE_CLOSE
                 {            
                              void* temp1 = createNode("Curly Brace Open","{");
                              void* temp2 = createNode("Curly Brace Close","}");
                              $$ = createNode("Initializer", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                 }
           | CURLY_BRACE_OPEN initializer_list COMMA CURLY_BRACE_CLOSE
                 {            
                              void* temp1 = createNode("Curly Brace Open","{");
                              void* temp2 = createNode("Comma",",");
                              void* temp3 = createNode("Curly Brace Close","}");
                              $$ = createNode("Initializer", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)temp3});
                 }
           ;

initializer_list: designation_opt initializer
                      { 
                              $$ = createNode("Initializer List", "",{(parsetree*)$1, (parsetree*)$2});
                      }
                | initializer_list COMMA designation_opt initializer
                      { 
                              void* temp = createNode("Comma",",");
                              $$ = createNode("Initializer List", "",{(parsetree*)$1,(parsetree*)temp,(parsetree*)$3,(parsetree*)$4});
                      }
                ;

designation_opt: designation
                     { $$ = createNode("Designation", "",{(parsetree*)$1}); }
               |
                     { $$ = createNode("Designation", "epsilon"); }
               ;

designation: designator_list ASSIGN
                 { 
                              void* temp = createNode("Assign","=");
                              $$ = createNode("Designation", "",{(parsetree*)$1,(parsetree*)temp});
                 }      
           ;

designator_list: designator
                     { $$ = createNode("Designator List", "",{(parsetree*)$1}); }
               | designator_list designator
                     {          
                              $$ = createNode("Designator List", "",{(parsetree*)$1,(parsetree*)$2});
                     }
               ;

designator: SQUARE_BRACE_OPEN constant_expression SQUARE_BRACE_CLOSE
                { 
                              void* temp1 = createNode("Square Brace Open","[");
                              void* temp2 = createNode("Square Brace Close","]");
                              $$ = createNode("Designator", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                }
          | DOT IDENTIFIER
                { 
                              void* temp1 = createNode("Dot",".");
                              void* temp2 = createNode("Identifier", $2);
                              $$ = createNode("Designator", "",{(parsetree*)temp1,(parsetree*)temp2});
                }
          ;

statement: labeled_statement
               {$$ = createNode("Statement", "",{(parsetree*)$1});}
         | compound_statement
               {  $$ = createNode("Statement", "",{(parsetree*)$1});}
         | expression_statement
               {  $$ = createNode("Statement", "",{(parsetree*)$1});}
         | selection_statement
               {  $$ = createNode("Statement", "",{(parsetree*)$1});}
         | iteration_statement
               { $$ = createNode("Statement", "",{(parsetree*)$1});}
         | jump_statement
               { $$ = createNode("Statement", "",{(parsetree*)$1});}
         ;

labeled_statement: IDENTIFIER COLON statement
                       { void* temp1 = createNode("Identifier", $1);
                         void* temp2 = createNode("Colon",":");
                         $$ = createNode("Labeled Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3});
                       }
                 | CASE constant_expression COLON statement
                       { void* temp1 = createNode("Case","case");
                         void* temp2 = createNode("Colon",":");
                         $$ = createNode("Labeled Statement", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)$4});
                       }
                 | DEFAULT COLON statement
                       { void* temp1 = createNode("Default","default");
                         void* temp2 = createNode("Colon",":");
                         $$ = createNode("Labeled Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3});
                       }
                 ;

compound_statement: CURLY_BRACE_OPEN block_item_list_opt CURLY_BRACE_CLOSE
                        { void* temp1 = createNode("Curly Brace Open","{");
                          void* temp2 = createNode("Curly Brace Close","}");
                          $$ = createNode("Compound Statement", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                        }
                  ;

block_item_list_opt: block_item_list
                         { $$ = createNode("Block Item List", "",{(parsetree*)$1}); }
                   |
                         { $$ = createNode("Block Item List", "epsilon"); }
                   ;

block_item_list: block_item
                     {  $$ = createNode("Block Item List", "",{(parsetree*)$1}); }
               | block_item_list block_item
                     { 
                        $$ = createNode("Block Item List", "",{(parsetree*)$1,(parsetree*)$2});
                     }
               ;

block_item: declaration
                { $$ = createNode("Block Item", "",{(parsetree*)$1}); }
          | statement
                { $$ = createNode("Block Item", "",{(parsetree*)$1}); }
          ;

expression_statement: expression_opt SEMICOLON
                          { void* temp = createNode("Semicolon",";");
                            $$ = createNode("Expression Statement", "",{(parsetree*)$1,(parsetree*)temp});
                          }
                    ;

expression_opt: expression
                    {   $$ = createNode("Expression", "",{(parsetree*)$1}); }
              |
                    {  $$ = createNode("Expression", "epsilon"); }
              ;

selection_statement: IF PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement
                         { 
                              void* temp1 = createNode("If","if");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Parenthesis Close",")");
                              $$ = createNode("Selection Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5});
                         }
                   | IF PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement ELSE statement
                         { 
                              void* temp1 = createNode("If","if");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Parenthesis Close",")");
                              void* temp4 = createNode("Else","else");
                              $$ = createNode("Selection Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp4,(parsetree*)$7});
                         }
                   | SWITCH PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement
                         { 
                              void* temp1 = createNode("Switch","switch");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Parenthesis Close",")");
                              $$ = createNode("Selection Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5});
                          }
                   ;

iteration_statement: WHILE PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement
                         { 
                              void* temp1 = createNode("While","while");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Parenthesis Close",")");
                              $$ = createNode("Iteration Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5});
                          }
                   | DO statement WHILE PARENTHESIS_OPEN expression PARENTHESIS_CLOSE SEMICOLON
                         { 
                              void* temp1 = createNode("Do","do");
                              void* temp2 = createNode("While","while");
                              void* temp3 = createNode("Parenthesis Open","(");
                              void* temp4 = createNode("Parenthesis Close",")");
                              void* temp5 = createNode("Semicolon",";");
                              $$ = createNode("Iteration Statement", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp4,(parsetree*)temp5});
                          }
                   | FOR PARENTHESIS_OPEN expression_opt SEMICOLON expression_opt SEMICOLON expression_opt PARENTHESIS_CLOSE statement
                         {    
                              void* temp1 = createNode("For","for");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Semicolon",";");
                              void* temp4 = createNode("Semicolon",";");
                              void* temp5 = createNode("Parenthesis Close",")");
                              $$ = createNode("Iteration Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$5,(parsetree*)temp4,(parsetree*)$7,(parsetree*)temp5,(parsetree*)$9});
                          }
                   | FOR PARENTHESIS_OPEN  declaration expression_opt SEMICOLON expression_opt PARENTHESIS_CLOSE statement
                         { 
                              void* temp1 = createNode("For","for");
                              void* temp2 = createNode("Parenthesis Open","(");
                              void* temp3 = createNode("Semicolon",";");
                              void* temp4 = createNode("Parenthesis Close",")");
                              $$ = createNode("Iteration Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)$3,(parsetree*)temp3,(parsetree*)$4,(parsetree*)temp3,(parsetree*)$6,(parsetree*)temp4,(parsetree*)$8});
                         }
                   ;

jump_statement: GOTO IDENTIFIER SEMICOLON
                    { 
                              void* temp1 = createNode("Goto","goto");
                              void* temp2 = createNode("Identifier", $2);
                              void* temp3 = createNode("Semicolon",";");
                              $$ = createNode("Jump Statement", "",{(parsetree*)temp1,(parsetree*)temp2,(parsetree*)temp3});
                    }
              | CONTINUE SEMICOLON
                    { 
                              void* temp1 = createNode("Continue","continue");
                              void* temp2 = createNode("Semicolon",";");
                              $$ = createNode("Jump Statement", "",{(parsetree*)temp1,(parsetree*)temp2});
                     }
              | BREAK SEMICOLON
                    { 
                              void* temp1 = createNode("Break","break");
                              void* temp2 = createNode("Semicolon",";");
                              $$ = createNode("Jump Statement", "",{(parsetree*)temp1,(parsetree*)temp2});
                    }
              | RETURN expression_opt SEMICOLON
                    { 
                              void* temp1 = createNode("Return","return");
                              void* temp2 = createNode("Semicolon",";");
                              $$ = createNode("Jump Statement", "",{(parsetree*)temp1,(parsetree*)$2,(parsetree*)temp2});
                    }
              ;

translation_unit: external_declaration
                      { 
                              $$ = createNode("Translation Unit", "",{(parsetree*)$1});
                              head = (parsetree*)$$;
                      }
                | translation_unit external_declaration
                      { 
                              $$ = createNode("Translation Unit", "",{(parsetree*)$1,(parsetree*)$2});
                              head = (parsetree*)$$;
                       }
                ;
unit:    translation_unit
            {
                  $$ = $1;
                  head = (parsetree*)$$;
                  printTree(head,0);
            }
            ;

external_declaration: function_definition
                          { $$ = createNode("External Declaration", "",{(parsetree*)$1}); }
                    | declaration
                          {   $$ = createNode("External Declaration", "",{(parsetree*)$1});
                          }
                    ;

function_definition: declaration_specifiers declarator declaration_list_opt compound_statement
                         { 
                              $$ = createNode("Function Definition", "",{(parsetree*)$1,(parsetree*)$2,(parsetree*)$3,(parsetree*)$4});
                         }
                   ;

declaration_list_opt: declaration_list
                          { $$ = createNode("Declaration List", "",{(parsetree*)$1}); }
                    |
                          { $$ = createNode("Declaration List", "epsilon"); }
                    ;

declaration_list: declaration
                      { $$ = createNode("Declaration List", "",{(parsetree*)$1}); }
                | declaration_list declaration
                      { $$ = createNode("Declaration List", "",{(parsetree*)$1,(parsetree*)$2}); }
                ;

%%

void yyerror(char *s) {
    printf("Error occurred: %s\n", s);
    printf("Line no.: %d\n", yylineno);
    printf("Unable to parse: %s\n", yytext);    
}