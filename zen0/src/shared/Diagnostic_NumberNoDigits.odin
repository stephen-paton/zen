package zen0__shared

// A part of a number with no digits
Diagnostic_NumberNoDigits :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // Where the digits should start
    base: DigitBase,         // The base of the part
}
