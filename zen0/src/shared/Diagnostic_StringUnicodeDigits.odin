package zen0__shared

// A `\u{…}` escape without 1 to 6 hex digits
Diagnostic_StringUnicodeDigits :: struct {
    token_index: TokenIndex, // The text
    pos: ByteOffset,         // The `\`
}
