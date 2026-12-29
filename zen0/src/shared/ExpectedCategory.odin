package zen0__shared

// Something expected that many different tokens could begin
ExpectedCategory :: enum u8 {
    _Expression,  // An expression
    _Declaration, // A declaration
    _ListItem,    // A list item whose role isn't known yet (of a brace literal, or of an unsettled postfix step)
    _Name,        // A name
    _Type,        // A type
    _Parameter,   // A parameter of a procedure literal
    _Argument,    // An argument of a call or a type application
}
