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
        token := next_token(&lexer)

        append(&token_list, token)

        if token.kind == ._EOF { break }
    }

    diagnostics = lexer.diagnostics

    return
}

// The most bytes a source can hold (any larger is rejected before lexing)
//
// It leaves every 32-bit index the stages build from a source room to spare (a source makes at most about 6 events per
// byte, and events outnumber the tokens and nodes)
@(private="file")
SOURCE_SIZE_MAX :: 1 << 27
