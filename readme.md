# TinyC Compiler

**Name:** Gaurav Roy
**Roll No:** 22CS10082

## Overview

This project implements a compiler for TinyC, a simplified subset of the C programming language. The compiler is developed in three main stages, each building upon the previous one:
1.  **Part 1: Lexical Analysis**: A lexical analyzer (lexer) to tokenize the TinyC source code.
2.  **Part 2: Syntax Analysis**: A syntax analyzer (parser) to build a parse tree from the token stream.
3.  **Part 3: Intermediate Code Generation**: A translator that performs semantic analysis and generates Three-Address Code (TAC) in the form of quadruples.

The entire project is built using C++, Flex, and Bison.

## Process

### Part 1: Lexical Analyzer

The first part of the compiler is the lexical analyzer, which scans the input TinyC code and converts it into a sequence of tokens. Each token represents a fundamental building block of the language, such as keywords, identifiers, constants, and operators.

This was implemented using **Flex**, a tool for generating scanners. The patterns for different tokens are defined using regular expressions in the `.l` file.

Here's a snippet from `Part1/ass3_22CS10080_22CS10082.l` defining the patterns for identifiers and keywords:

```c
/* Identifiers */
NON_DIGIT [a-zA-Z_]
DIGIT     [0-9]
IDENTIFIER {NON_DIGIT}({DIGIT}|{NON_DIGIT})*

/* Keywords */
KEYWORD "auto"|"break"|"case"|"char"|"const"|"continue"|"default"|"do"|"double"|"else"|"enum"|"extern"|"float"|"for"|"goto"|"if"|"inline"|"int"|"long"|"register"|"restrict"|"return"|"short"|"signed"|"sizeof"|"static"|"struct"|"switch"|"typedef"|"union"|"unsigned"|"void"|"volatile"|"while"|"_Bool"|"_Complex"|"_Imaginary"
```

### Part 2: Syntax Analyzer

The second part involves building a parser that takes the stream of tokens from the lexer and verifies if it conforms to the grammatical rules of TinyC. The parser is built using **Bison**, a parser generator.

The grammar for TinyC is specified in the `.y` file. Upon successful parsing, a parse tree is generated, which represents the syntactic structure of the source code.

Below is a sample grammar rule from `Part2/tinyC2_22CS10080_22CS10082.y` for an `if-else` statement:

```y
selection_statement: IF PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement
                   | IF PARENTHESIS_OPEN expression PARENTHESIS_CLOSE statement ELSE statement
```

### Part 3: Intermediate Code Generator

The final part of the project is to generate intermediate code from the syntactically correct TinyC program. This stage involves:
-   **Semantic Analysis**: Building a symbol table to store information about identifiers (variables, functions, etc.) and performing type checking.
-   **Three-Address Code (TAC) Generation**: Translating the source code into a low-level intermediate representation called quadruples.

The symbol table and quad generation logic are defined in `Part3/ass5_22CS10080_22CS10082_translator.h` and its corresponding `.cxx` file. The grammar rules in the Bison file are augmented with actions to perform these tasks.

Here is the structure for a `quad` from `Part3/ass5_22CS10080_22CS10082_translator.h`:

```cpp
class quad {
public:
    string op;
    string arg1;
    string arg2;
    string result;

    // ... constructors and methods ...
};
```

## Outcome

The final compiler is capable of:
1.  Tokenizing a given TinyC source file.
2.  Parsing the token stream to validate the program's syntax and build a parse tree.
3.  Performing semantic checks, including type checking, with the help of a symbol table.
4.  Generating Three-Address Code (quadruples) for the input program, which can then be used by a code generator to produce machine code.

The project provides a foundational understanding of the different phases of a compiler and the tools used to build them. The modular design allows for each part to be tested independently and integrated to form the complete compiler.
