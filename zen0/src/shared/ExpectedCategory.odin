package zen0__shared

// Something expected that many different tokens could begin
ExpectedCategory :: enum u8 {
    _Expression,  // An expression
    _Declaration, // A declaration
    _Item,        // An item of a brace literal
    _Name,        // A name
    _Type,        // A type
    _Parameter,   // A parameter of a procedure literal
}
