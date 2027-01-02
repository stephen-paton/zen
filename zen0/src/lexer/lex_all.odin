package zen0__lexer

import "core:unicode/utf8"

import "../shared"

// Lexes all of `src` into tokens, ending in an `_EOF` token
//
// Returns:
// - `token_list` - the lexed tokens
// - `diagnostics` - the errors encountered, each saying what went wrong and where
//
// `src` must be at most `SOURCE_SIZE_MAX` bytes, and valid UTF-8
//
// `token_list` and `diagnostics` must be freed
lex_all :: proc(src: string) -> (token_list: [dynamic]shared.Token, diagnostics: [dynamic]shared.Diagnostic) {
    ensure(len(src) <= SOURCE_SIZE_MAX, "source over SOURCE_SIZE_MAX bytes")
    assert(utf8.valid_string(src), "source not valid UTF-8")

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
