package zen0__shared

// The base a part of a number is written in
DigitBase :: enum u8 {
    _Binary,  // Base 2 (`0b`)
    _Octal,   // Base 8 (`0o`)
    _Decimal, // Base 10 (`0d`, or no prefix)
    _Hex,     // Base 16 (`0h`)
}
