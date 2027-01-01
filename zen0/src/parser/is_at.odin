package zen0__parser

import "../shared"

// Returns whether the next significant token is of `kind`
is_at :: proc(parser: ^Parser, kind: shared.TokenKind) -> (is: bool) {
    is = current_kind(parser) == kind

    return
}
