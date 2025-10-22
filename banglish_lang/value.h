#ifndef VALUE_H
#define VALUE_H

typedef enum ValueType {
    VALUE_NUMBER,
    VALUE_STRING
} ValueType;

typedef struct Value {
    ValueType type;
    double number;
    char *string;
} Value;

#endif /* VALUE_H */
