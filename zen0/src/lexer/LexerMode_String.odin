package zen0__lexer

// A string the lexer is inside of (after its `"` or `|"`)
LexerMode_String :: struct {
    opener_index: i32, // The `"` or `|"` (for `Diagnostic_StringUnclosed`)
    is_line: bool,     // A `|"` line (it runs to the end of the line, with no closer)
    is_raw: bool,      // After `@raw` (it has no escapes)
}
