package zen0__shared

// A `\u{…}` escape whose value isn't a Unicode scalar value (above `10FFFF`, or a surrogate)
Diagnostic_StringUnicodeValue :: struct {
    token_index: TokenIndex, // The text
    pos: ByteOffset,         // The `\`
}
