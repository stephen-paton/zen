package zen0__lexer

import "../shared"

// Lexes all of `src`, ending with an `_EOF` token, along with the diagnostics the lexer reports (both owned by the
// caller)
//
// Token offsets are 32-bit, so `src` must be shorter than `max(i32)` bytes (the driver rejects larger files before
// lexing)
lex_all :: proc(src: string) -> (token_list: [dynamic]shared.Token, diagnostics: [dynamic]shared.Diagnostic) {
    assert(len(src) < int(max(i32)), "source too large for 32-bit token offsets")

    lexer := Lexer { src = src, raw_index = -1 }
    defer delete(lexer.modes)

    for {
        token := next_token(&lexer)

        append(&token_list, token)

        if token.kind == ._EOF { break }
    }

    diagnostics = lexer.diagnostics

    return
}
