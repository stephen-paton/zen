package zen0__shared

// A character in a number that isn't a digit of its part's base
Diagnostic_NumberDigit :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // The character
    base: DigitBase,         // The base of the part it's in
}
