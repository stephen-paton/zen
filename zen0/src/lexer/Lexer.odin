package zen0__lexer

import "../shared"

Lexer :: struct {
    src: string,
    pos: int,
    token_index: i32,                        // The index of the token `next_token` is producing
    diagnostics: [dynamic]shared.Diagnostic,
}
