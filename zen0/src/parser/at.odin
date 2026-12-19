package zen0__parser

import "../lexer"

// Whether the next significant token is of `kind`
at :: proc(parser: ^Parser, kind: lexer.TokenKind) -> (is: bool) {
    is = current(parser) == kind

    return
}
