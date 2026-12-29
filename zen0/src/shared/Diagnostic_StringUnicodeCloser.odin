package zen0__shared

// A character in a `\u{` escape that is neither a hex digit nor its closing `}`
Diagnostic_StringUnicodeCloser :: struct {
    token_index: i32, // The text
    pos: i32,         // The character (or the end of the text)
}
