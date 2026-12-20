package zen0__parser

import "../lexer"

// The kind of the next significant token
current :: proc(parser: ^Parser) -> (kind: lexer.TokenKind) {
    kind = peek(parser, 0)

    return
}
