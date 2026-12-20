package zen0__parser

// Something expected that many different tokens could begin
ExpectedCategory :: enum u8 {
    _Expression,
    _Declaration,
    _Item,
    _Name,
    _Type,
}
