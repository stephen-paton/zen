package zen0__lexer

import "../shared"

// A string the lexer is inside of (after its `"` or `|"`)
LexerMode_String :: struct {
    opener_index: shared.TokenIndex, // The `"` or `|"` (for `Diagnostic_StringUnclosed`)
    is_line: bool,                   // A `|"` line (it runs to the end of the line, with no closer)
    is_raw: bool,                    // After `@raw` (it has no escapes)
}
