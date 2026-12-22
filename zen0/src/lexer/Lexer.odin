package zen0__lexer

import "../shared"

Lexer :: struct {
    src: string,
    pos: int,
    token_index: i32,                        // The index of the token `next_token` is producing
    diagnostics: [dynamic]shared.Diagnostic,
    modes: [dynamic]LexerMode,               // What the lexer is inside of (the innermost is last)
    raw_index: i32,                          // The `@raw` still waiting for its string (or `-1` if there is none)
}
