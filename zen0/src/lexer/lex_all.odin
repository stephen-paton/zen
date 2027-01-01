package zen0__lexer

import "../shared"

// Lexes all of `src`, ending with an `_EOF` token, along with the diagnostics the lexer reports (both owned by the
// caller)
//
// `src` must be at most `SOURCE_SIZE_MAX` bytes (the driver rejects larger files before lexing)
lex_all :: proc(src: string) -> (token_list: [dynamic]shared.Token, diagnostics: [dynamic]shared.Diagnostic) {
    ensure(len(src) <= SOURCE_SIZE_MAX, "source over SOURCE_SIZE_MAX bytes")

    lexer := Lexer { src = src }
    defer delete(lexer.modes)

    for {
        token := lex_next_token(&lexer)

        append(&token_list, token)

        if token.kind == ._EOF { break }
    }

    diagnostics = lexer.diagnostics

    return
}
