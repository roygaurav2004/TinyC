#include "lex.yy.c"
#define print(p)        \
    for (auto it : (p)) \
        cout << it << endl;

class symboltable
{
public:
    string token_name;
    string lexeme;
    int t;
    symboltable *next;
    symboltable(string tn, string l, int tt) : token_name(tn), lexeme(l), t(tt), next(nullptr) {}
};

symboltable *addTable(symboltable *head, string tn, string l, int t)
{
    if (head == NULL)
    {
        symboltable *cur = new symboltable(tn, l, t);
        return cur;
    }
    symboltable *cur = head;
    while (cur != nullptr)
    {
        if (cur->token_name == tn && cur->lexeme == l)
            return head;
        cur = cur->next;
    }
    symboltable *new_node = new symboltable(tn, l, t);
    new_node->next = head;
    return new_node;
}

symboltable *root = nullptr;

void printSymbolTable()
{
    symboltable *cur = root;
    vector<string> k, i, c, s, p;
    while (cur != nullptr)
    {
        if (cur->t == keyword)
            k.push_back(cur->lexeme);
        else if (cur->t == identifier)
            i.push_back(cur->lexeme);
        else if (cur->t == constant)
            c.push_back(cur->lexeme);
        else if (cur->t == string_literal)
            s.push_back(cur->lexeme);
        else if (cur->t == punctuator)
            p.push_back(cur->lexeme);

        cur = cur->next;
    }
    // Keyword
    cout << "\nThe keywords are : " << endl;
    print(k);
    // Identifier
    cout << "\nThe identifiers are : " << endl;
    print(i);
    // Const
    cout << "\nThe constants are : " << endl;
    print(c);
    // Sting Literal
    cout << "\nThe string literals are : " << endl;
    print(s);
    // Punctuator
    cout << "\nThe punctuators are : " << endl;
    print(p);
}

int main()
{
    int token;
    while (token = yylex())
    {
        switch (token)
        {
        case keyword:
        {
            cout << "<Keyword," << yytext << " >" << endl;
            string temp(yytext);
            root = addTable(root, "Keyword", temp, keyword);
            break;
        }
        case constant:
        {
            cout << "<Constant," << yytext << " >" << endl;
            string temp(yytext);
            root = addTable(root, "Constant", temp, constant);
            break;
        }
        case identifier:
        {
            cout << "<Identifier," << yytext << " >" << endl;
            string temp(yytext);
            root = addTable(root, "Identifier", temp, identifier);
            break;
        }
        case string_literal:
        {
            cout << "<String_Literal," << yytext << " >" << endl;
            string temp(yytext);
            root = addTable(root, "String_Literal", temp, string_literal);
            break;
        }
        case punctuator:
        {
            cout << "<Punctuator," << yytext << " >" << endl;
            string temp(yytext);
            root = addTable(root, "Punctuator", temp, punctuator);
            break;
        }
        case multi_line_comment:
            cout << "<Multi Line Comment, " << yytext << " >" << endl;
            break;
        case single_line_comment:
            cout << "<Single Line Comment," << yytext << " >" << endl;
            break;
        default:
            cout << "Invalid C literal used " << endl;
        }
    }
    printSymbolTable();
    return 0;
}

int yywrap()
{
    return 1;
}