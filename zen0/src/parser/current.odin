package zen0__parser

import "../shared"

// The kind of the next significant token
current :: proc(parser: ^Parser) -> (kind: shared.TokenKind) {
    kind = peek(parser, 0)

    return
}
