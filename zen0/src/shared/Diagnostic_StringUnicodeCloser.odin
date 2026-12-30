package zen0__shared

// A character in a `\u{` escape that is neither a hex digit nor its closing `}`
Diagnostic_StringUnicodeCloser :: struct {
    token_index: TokenIndex, // The text
    pos: ByteOffset,         // The character (or the end of the text)
}
