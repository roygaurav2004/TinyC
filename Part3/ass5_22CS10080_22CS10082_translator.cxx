
#include "lex.yy.c"
#include "ass5_22CS10080_22CS10082.tab.c"
using namespace std;

// Global variables . also defined in the header file
symbol *currSymbol;
symTable *currST;
symTable *glblST;
quadArray quadList;
int STCnt;
string containerName;

// for storing the last type encountered
string varType;

// a. constructors and functions for the symType class
symType::symType(string t, symType *arrT, int w) : type(t), width(w), arrType(arrT) {}

// b. constructors and functions for the symbol class
symbol::symbol(string n, string t, symType *arrT, int w) : name(n), value("-"), offset(0), nestedTable(NULL)
{
    type = new symType(t, arrT, w);
    size = retSize(type);
}

symbol *symbol::update(symType *t)
{
    if (t == nullptr)
    {
        cerr << "Error: Cannot update symbol type to nullptr." << endl;
        return this;
    }
    // Update the type and size for the symbol
    type = t;
    size = retSize(t);
    return this;
}

// c. constructors and functions for the symTable class
symTable::symTable(string n) : name(n), tempCnt(0) {}

symbol *symTable::lookup(string n)
{
    // search for the symbol in the symbol table
    for (auto it = table.begin(); it != table.end(); ++it)
    {
        if (it->name == n)
        {
            return &(*it); //if foung, return pointer to the symbol
        }
    }

    // If not found, search in the parent symbol tables
    if (par != nullptr)
    {
        symbol *s = par->lookup(n);
        if (s != nullptr)
        {
            return s; // Return the symbol found in the parent table
        }
    }

    // If not found and this is the current symbol table, create a new symbol
    if (currST)
    {
        symbol *symTemp = new symbol(n); // allocate memory to new symbol
        table.push_back(*symTemp);       // Add symbol to the table
        return &(*table.rbegin());        // Return pointer to the newly added symbol
    }

    // If the symbol is still not found, return nullptr
    return nullptr;
}

symbol* generateSymbol(string &name, symType *typ, string ini){
    symbol* symTemp = new symbol(name);
    symTemp->type = typ;
    symTemp->value = ini; 
    symTemp->size = retSize(typ);
    return symTemp;
}

symbol *symTable::gentemp(symType *t, string initVal)
{
    // create a new temporary
    string n = "t";
    n += to_string(currST->tempCnt++);
    symbol *symTemp = generateSymbol(n,t,initVal);
    // Add the temporary to the symbol table
    currST->table.emplace_back(*symTemp);
    return &(*(currST->table.rbegin()));
}

void symTable::print()
{
    int var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }
    cout << "Symbol Table: " << setfill(' ') << left << setw(50) << this->name;
    cout << "Parent Table: " << setfill(' ') << left << setw(50) << ((this->par != NULL) ? this->par->name : "NULL") << endl;
    var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }

    // Table Heading
    cout << setfill(' ') << left << setw(25) << "Name";
    cout << left << setw(25) << "Type";
    cout << left << setw(20) << "Initial Value";
    cout << left << setw(15) << "Size";
    cout << left << setw(15) << "Offset";
    cout << left << "Nested" << endl;

    var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }

    list<symTable *> tList;

    // Print the symbols in the symbol table
    for (auto &entry : this->table)
    {
        cout << left << setw(25) << entry.name;
        cout << left << setw(25) << typeCheck(entry.type);
        cout << left << setw(20) << (!entry.value.empty() ? entry.value : "-");
        cout << left << setw(15) << entry.size;
        cout << left << setw(15) << entry.offset;

        // Check for nested table and print its name or "NULL"
        if (entry.nestedTable != NULL)
        {
            cout << left << entry.nestedTable->name << endl;
            // add the nested table to the list for printing recursively
            tList.push_back(entry.nestedTable);
        }
        else cout << "NULL" << endl;
    }

    var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }
    cout << endl;

    // Recursive call for the print function to print the nested symbol tables
    for (auto nested : tList) nested->print();
}

void symTable::update()
{
    
    list<symTable *> nestedTables;
    int currentOffset = 0;

    // Update the offsets of the symbols based on their sizes
    
    for (auto &entry : table)
    {
        // Set the offset for the current symbol
        entry.offset = currentOffset;

        // Update the offset for the next symbol
        currentOffset += entry.size;

        // Check if the current symbol has a nested table and add it to the list if i exists
        if (entry.nestedTable != nullptr) nestedTables.push_back(entry.nestedTable);
    }

    // recursive call to the update function to update the offsets of symbols of the nested symbol tables
    for (auto *nestedTable : nestedTables) nestedTable->update();
}

// constructors and functions for the quad class
quad::quad(string res, string arg_1, string operation, string arg_2) : result(res), arg1(arg_1), op(operation), arg2(arg_2) {}

quad::quad(string res, int arg_1, string operation, string arg_2) : result(res), op(operation), arg2(arg_2)
{
    arg1 = to_string(arg_1);
}

quad::quad(string res, float arg_1, string operation, string arg_2) : result(res), op(operation), arg2(arg_2)
{
    arg1 = to_string(arg_1);
}

void quad::print()
{
    static unordered_map<string, int> mp = {
        {"label", 1}, {"goto", 2}, {"param", 3}, {"return", 3}, {"call", 4},
        {"= &", 5}, {"= *", 5}, {"= -", 5}, {"= ~", 5}, {"= !", 5},
        {"[]=", 6}, {"=[]", 7}, {"=", 8}, {"*=", 9},
        {"+", 10}, {"-", 10}, {"*", 10}, {"/", 10}, {"%", 10},
        {"^", 10}, {"|", 10}, {"&", 10}, {"<<", 10}, {">>", 10},
        {"==", 11}, {"!=", 11}, {"<", 11}, {">", 11}, {"<=", 11}, {">=", 11}
    };

    // Get the mapped int value for the operation
    int cur = mp.count(op) ? mp[op] : -1;

    switch (cur) {
        case 1:
            cout << result << ": ";
            break;
        case 2:
            cout << "goto " << result;
            break;
        case 3:
            cout << op << " " << result;
            break;
        case 4:
            cout << result << " = call " << arg1 << ", " << arg2;
            break;
        case 5:
            cout << result << " = " << op.substr(2) << arg1;
            break;
        case 6:
            cout << result << "[" << arg1 << "] = " << arg2;
            break;
        case 7:
            cout << result << " = " << arg1 << "[" << arg2 << "]";
            break;
        case 8:
            cout << result << " = " << arg1;
            break;
        case 9:
            cout << "*" << result << " = " << arg1;
            break;
        case 10:
            cout << result << " = " << arg1 << " " << op << " " << arg2;
            break;
        case 11:
            cout << "if " << arg1 << " " << op << " " << arg2 << " goto " << result;
            break;
        default:
            cout << "Unknown Operator: " << op;
            break;
    }
}

// constructors and functions for the quadArray class
void quadArray::print()
{
    int var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }
    cout << "THREE ADDRESS CODE (TAC):" << endl;
    var = 0;
    while(var < 120){
        cout<<'-';
        if(var == 119) cout<<endl;
        var++;
    }

    int cnt = 0;
    // Print each of the quads
    for (auto &quad : this->quads){
        // Check if the quad is a label or not
        if (quad.op == "label") cout << endl << left << setw(4) << cnt << ": ";
        else cout << left << setw(4) << cnt << ":    ";

        // Print the quad
        quad.print();
        cout << endl;

        cnt++; 
    }
}

// emit functions
void emit(string op, string res, string arg1, string arg2)
{
    quad *q = new quad(res, arg1, op, arg2);
    quadList.quads.emplace_back(*q);
}

void emit(string op, string res, int arg1, string arg2)
{
    quad *q = new quad(res, arg1, op, arg2);
    quadList.quads.emplace_back(*q);
}

void emit(string op, string res, float arg1, string arg2)
{
    quad *q = new quad(res, arg1, op, arg2);
    quadList.quads.emplace_back(*q);
}

// makelist function
list<int> makelist(int i)
{
    list<int> tempList;
    tempList.push_back(i);
    return tempList;
}

// merge function
list<int> merge(list<int> &l1, list<int> &l2)
{
    l1.merge(l2);
    return l1;
}

// backpatch function
void backpatch(list<int> lst, int addr)
{
    // convert the address to a string and update the result of each quad in the list
    string str = to_string(addr);

    for (const int &index : lst)
    {
        // Check if the index is within correct bounds
        if (index >= 0 && index < quadList.quads.size())
        {
            quadList.quads[index].result = str;
        }
    }
}

// sameType functions
bool sameType(symbol *&sym1, symbol *&sym2)
{
    symType *t1 = sym1->type;
    symType *t2 = sym2->type;

    bool chk = sameType(t1, t2);

    if (chk)
        return true;
    else if (sym2 = convType(sym2, t1->type))
        return true;
    else if (sym1 = convType(sym1, t2->type))
        return true;
    else
        return false;
}

bool sameType(symType *t1, symType *t2)
{
    if (t1 == NULL && t2 == NULL)
        return true;
    else if (t1 == NULL || t2 == NULL)
        return false;
    else if (t1->type != t2->type)
        return false;

    return sameType(t1->arrType, t2->arrType);
}

// convType function

symbol *convType(symbol *s, string t)
{
    symbol *var = symTable::gentemp(new symType(t));

    // Check for type conversion based on target type first
    if (t == "float") 
    {
        if (s->type->type == "int")
        {
            emit("=", var->name, "int2float(" + s->name + ")");
            return var;
        }
        else if (s->type->type == "char")
        {
            emit("=", var->name, "char2float(" + s->name + ")");
            return var;
        }
    } 
    else if (t == "int") 
    {
        if (s->type->type == "float")
        {
            emit("=", var->name, "float2int(" + s->name + ")");
            return var;
        }
        else if (s->type->type == "char")
        {
            emit("=", var->name, "char2int(" + s->name + ")");
            return var;
        }
    } 
    else if (t == "char") 
    {
        if (s->type->type == "float")
        {
            emit("=", var->name, "float2char(" + s->name + ")");
            return var;
        }
        else if (s->type->type == "int")
        {
            emit("=", var->name, "int2char(" + s->name + ")");
            return var;
        }
    }

    return s; // If no conversion is made, return the original symbol
}


// convIntToBool function
expression *convIntToBool(expression *expr)
{
    if (expr->type != "bool")
    {
        expr->falselist = makelist(nextinstr()); // Add falselist for boolean expressions
        emit("==", expr->loc->name, "0");
        expr->truelist = makelist(nextinstr()); // Add truelist for boolean expressions
        emit("goto", "");
    }
    return expr;
}

// convBoolToInt function
expression *convBoolToInt(expression *expr)
{
    if (expr->type == "bool")
    {
        expr->loc = symTable::gentemp(new symType("int"));
        backpatch(expr->truelist, nextinstr());
        emit("=", expr->loc->name, "true");
        emit("goto", to_string(nextinstr() + 1));
        backpatch(expr->falselist, nextinstr());
        emit("=", expr->loc->name, "false");
    }
    return expr;
}

void changeTable(symTable *nt)
{
    currST = nt;
}

int nextinstr()
{
    return quadList.quads.size();
}

int retSize(symType *t)
{
    if (t->type == "arr")
        return t->width * retSize(t->arrType);
    else if (t->type == "char")
        return 1;
    else if (t->type == "int" || t->type == "ptr")
        return 4;
    else if (t->type == "float")
        return 8;
    else if (t->type == "void" || t->type == "func")
        return 0;
    else
        return -1;
}

string typeCheck(symType *t)
{
    if (t == NULL) return "null";

    static unordered_map<string, int> mp = {
        {"void", 1}, {"char", 1}, {"int", 1}, {"float", 1},
        {"block", 1}, {"func", 1}, {"ptr", 2}, {"arr", 3}
    };

    int cur = mp.count(t->type) ? mp[t->type] : -1;

    string ans;
    switch (cur) {
        case 1:
            ans = t->type;
            break;
        case 2:
            ans=  "ptr(" + typeCheck(t->arrType) + ")";
            break;
        case 3:
            ans = "arr(" + to_string(t->width) + ", " + typeCheck(t->arrType) + ")";
            break;
        default:
            ans = "unknown";
    }
    return ans;
}

int main()
{
    STCnt = 0;                            // Initialize STCnt to 0
    glblST = new symTable("Global");     // Create global symbol table
    currST = glblST;                    // Make global symbol table the currently active symbol table
    containerName = "";

    yyparse();
    glblST->update();
    quadList.print(); // Print Three Address Code
    cout << endl;
    glblST->print(); // Print symbol tables

    return 0;
}