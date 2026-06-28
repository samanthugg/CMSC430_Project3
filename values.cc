// CMSC 430 Compiler Theory and Design
// Project 3
// Samantha Green
// Professor Renee McDonald
// Updated values.cc

#include <string>
#include <cmath>
#include <vector>
#include <algorithm>

using namespace std;

#include "values.h"
#include "listing.h"

// Converts hexadecimal string (e.g., "#aF2") to a double [cite: 10]
double hexToDec(char* hex) {
    return (double)strtol(hex + 1, NULL, 16);
}

// Converts character literals and escape sequences to ASCII values [cite: 28-29]
double charToDec(char* ch) {
    string s(ch);
    if (s.length() == 3) { // Format: 'a'
        return (double)s[1];
    }
    if (s.length() == 4 && s[1] == '\\') { // Format: '\n'
        switch (s[2]) {
            case 'n': return 10; // Newline
            case 'f': return 12; // Form feed
            case 't': return 9;  // Tab
            case 'r': return 13; // Carriage return
            case 'b': return 8;  // Backspace
        }
    }
    return 0;
}

double evaluateArithmetic(double left, Operators operator_, double right) {
    switch (operator_) {
        case ADD:
            return left + right;
        case SUBTRACT:
            return left - right;
        case MULTIPLY:
            return left * right;
        case DIVIDE:
            return left / right;
        case REM:
            return fmod(left, right); // Floating point remainder
        case EXPONENT:
            return pow(left, right);
        case AND:
            return left && right;
        case OR:
            return left || right;
    }
    return 0;
}

double evaluateRelational(double left, Operators operator_, double right) {
    switch (operator_) {
        case LESS:
            return left < right;
        case LESS_EQUAL:
            return left <= right;
        case GREATER:
            return left > right;
        case GREATER_EQUAL:
            return left >= right;
        case EQUAL:
            return left == right;
        case NOT_EQUAL:
            return left != right;
    }
    return 0;
}

// Implements the fold statement for list processing [cite: 181, 335-336]
double evaluateFold(double direction, Operators operator_, vector<double>* list) {
    if (list->empty()) return 0;

    double result;
    if (direction == LEFT_FOLD) {
        // Left Fold: ((3 - 2) - 1) = 0 [cite: 336, 340]
        result = (*list)[0];
        for (size_t i = 1; i < list->size(); i++) {
            result = evaluateArithmetic(result, operator_, (*list)[i]);
        }
    } else {
        // Right Fold: (3 - (2 - 1)) = 2 [cite: 336, 341-342]
        result = list->back();
        for (int i = list->size() - 2; i >= 0; i--) {
            result = evaluateArithmetic((*list)[i], operator_, result);
        }
    }
    return result;
}