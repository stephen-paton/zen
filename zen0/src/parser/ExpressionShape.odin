package zen0__parser

// The shape of an expression (a type, a value, or either, which only the checker can settle)
ExpressionShape :: enum u8 {
    _Type,      // A type
    _Value,     // A value
    _Unsettled, // Either a type or a value (settled by the checker)
}
