package zen0__parser

import "../shared"

// Returns whether a token of `kind` is one that the parser never sees
is_trivia :: proc(kind: shared.TokenKind) -> (is: bool) {
    #partial switch kind {
        case ._Whitespace, ._Comment, ._Comment_Doc_File, ._Comment_Doc_Next, ._Comment_Doc_Prev:
            is = true
    }

    return
}
