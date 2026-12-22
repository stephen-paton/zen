package zen0__lexer

import "../shared"

// The state of lexing one source file
Lexer :: struct {
    src: string,                             // The source being lexed
    pos: int,                                // The byte offset into `src` of the next character to lex
    token_index: i32,                        // The index of the token `next_token` is producing
    diagnostics: [dynamic]shared.Diagnostic, // The diagnostics reported so far, in order
    modes: [dynamic]LexerMode,               // What the lexer is inside of (the innermost is last)
    raw_index: i32,                          // The `@raw` still waiting for its string (or `-1` if there is none)
}
