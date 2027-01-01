package zen0__lexer

import "../shared"

// The state of lexing one source file
Lexer :: struct {
    src: string,                             // The source being lexed
    pos: int,                                // The byte offset into `src` of the next character to lex
    token_index: shared.TokenIndex,          // The index of the token `lex_next_token` is producing
    diagnostics: [dynamic]shared.Diagnostic, // The diagnostics reported so far, in the order found
    modes: [dynamic]LexerMode,               // What the lexer is inside of (the innermost is last)
    raw_index: Maybe(shared.TokenIndex),     // The `@raw` still waiting for its string, if any
}
