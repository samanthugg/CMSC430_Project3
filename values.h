// CMSC 430 6380 Compiler Theory and Design
// Project 3
// Samantha Green
// Professor Renee McDonald
// Updated values.h

#include <vector>

typedef char* CharPtr;

// Expanded enum to match all tokens used in scanner.l and parser.y
enum Operators {
    ADD, SUBTRACT, MULTIPLY, DIVIDE, REM, EXPONENT, 
    AND, OR, NOT, 
    LESS, LESS_EQUAL, GREATER, GREATER_EQUAL, EQUAL, NOT_EQUAL
};

// Fold direction constants
const double LEFT_FOLD = 0;
const double RIGHT_FOLD = 1;

// Function prototypes
double evaluateArithmetic(double left, Operators operator_, double right);
double evaluateRelational(double left, Operators operator_, double right);
double evaluateFold(double direction, Operators operator_, std::vector<double>* list);
double hexToDec(char* hex);
double charToDec(char* ch);