#include "lex.yy.c"
#include "y.tab.c"

void printTree(parsetree *root, int level)
{
    if (root == NULL)
        return;
    for (int i = 0; i < level; i++)
        cout << "  ";
    cout << root->data;
    if(root->children.size() == 0)
        cout << " : " << root->content;
    cout<<endl;
    for (auto it : root->children)
        printTree(it, level + 1);
}

int main()
{
    yyparse();
    return 0;
}

int yywrap()
{
    return 1;
}
