package zen0__parser

import "../shared"

// Returns the kind of the next significant token
current_kind :: proc(parser: ^Parser) -> (kind: shared.TokenKind) {
    kind = peek(parser, 0)

    return
}
