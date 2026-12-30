package zen0__shared

// A `\` in a string's text that isn't a known escape (or has nothing after it)
Diagnostic_StringEscape :: struct {
    token_index: TokenIndex, // The text
    pos: ByteOffset,         // The `\`
}
