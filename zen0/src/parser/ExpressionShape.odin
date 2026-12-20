package zen0__parser

// Whether an expression is a type, a value, or may be either (which only the checker can settle)
ExpressionShape :: enum u8 {
    _Type,
    _Value,
    _Unsettled,
}
