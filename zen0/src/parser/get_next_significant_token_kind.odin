package zen0__parser

import "../shared"

// Returns the kind of the next significant token
get_next_significant_token_kind :: proc(parser: ^Parser) -> (kind: shared.TokenKind) {
    kind = peek(parser, 0)

    return
}
