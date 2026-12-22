package zen0__parser

import "../shared"

// Returns whether the next significant token is of `kind`
at :: proc(parser: ^Parser, kind: shared.TokenKind) -> (is: bool) {
    is = current(parser) == kind

    return
}
