package zen0__lexer

import "../shared"

// Lex all of `src`, ending with an `_EOF` token
//
// Token offsets are 32-bit, so `src` must be shorter than `max(i32)` bytes (the driver rejects larger files before lexing)
lex_all :: proc(src: string) -> (token_list: [dynamic]shared.Token) {
    assert(len(src) < int(max(i32)), "source too large for 32-bit token offsets")

    lexer := Lexer { src = src }

    for {
        token := next_token(&lexer)
        
        append(&token_list, token)

        if token.kind == ._EOF { break }
    }

    return
}
