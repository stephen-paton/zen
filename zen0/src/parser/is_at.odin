package zen0__parser

import "../shared"

// Returns whether the next significant token is of `kind`
is_at :: proc(parser: ^Parser, kind: shared.TokenKind) -> (is: bool) {
    is = get_next_significant_token_kind(parser) == kind

    return
}
