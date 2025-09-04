/* Sample Test File */

extern float globalVar;
static const int maxLimit = 100;
register int regVar = 15;
_Bool flag = 0;
enum colors { Red = 0, Green, Blue, Yellow, Purple };

inline int square(int num)
{
    return num * num;
}


int main()
{
    // testing identifiers and constants
    unsigned long bigNumber = 9999999999;  // integer-constant
    enum colors favoriteColor = Blue;              // enum-constant
    double pi_value = 3.14159;                     // floating-constant
    double sci_val1 = 6.02E23;
    double sci_val2 = 1.23e-5;
    double sci_val3 = .45E+2;
    char grade = 'A';                              // character-constant
    char newline = '\n';

    // testing string literals
    char empty[] = " ";
    char sentence[] = "C programming is fun!\nLet's code.";

    // testing punctuators
    int x = 5, y = 10;
    x++;
    x--;
    x = x * y;
    x = x / y;
    x = x % y;
    x = x + y;
    x = x - y;
    x = x & y;
    x = x | y;
    x = x ^ y;
    x = ~y;
    x = x << y;
    x = x >> y;
    x = (x > y) ? x : y;
    x *= y;
    x /= y;
    x %= y;
    x += y;
    x -= y;
    x <<= 2;
    x >>= 2;
    x &= y;
    x ^= y;
    x |= y;

    switch(favoriteColor) {
        case Red:
            break;
        case Blue:
            break;
        default:
            break;
    }

    int count = 5;
    while(count > 0) {
        count--;
    }

    for(int i = 0; i < 10; i++) {
        if(i == 5)
            continue;
        else if(i == 9)
            break;
    }

    if(flag) {
        x = 50;
    } else {
        x = 100;
    }

    // Testing comments

    // Single-line comment: This line checks the value of x

    /* Multi-line comment: 
     * Demonstrating multi-line comment style 
     * and its usage in C programming. */

    return 0;
}
