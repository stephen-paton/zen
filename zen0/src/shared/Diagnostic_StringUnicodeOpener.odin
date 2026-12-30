package zen0__shared

// A `\u` without a `{` after it
Diagnostic_StringUnicodeOpener :: struct {
    token_index: TokenIndex, // The text
    pos: ByteOffset,         // The `\`
}
