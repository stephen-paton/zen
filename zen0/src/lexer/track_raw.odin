package zen0__lexer

import "../shared"

// Keeps track of a `@raw` waiting for its string, given the kind of the token just lexed
//
// Spaces and tabs keep it waiting, and a string's opener has already used it, so anything else means it is misplaced
track_raw :: proc(lexer: ^Lexer, kind: shared.TokenKind) {
    if kind != ._Whitespace && lexer.raw_index != -1 {
        append(&lexer.diagnostics, shared.Diagnostic_RawMisplaced { token_index = lexer.raw_index })

        lexer.raw_index = -1
    }

    if kind == ._Keyword_Raw { lexer.raw_index = lexer.token_index }
}
