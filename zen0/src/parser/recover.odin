package zen0__parser

import "../shared"

// Wraps everything up to the next token in `stop` in an `_Error` node
//
// Nested parentheses, braces and brackets are skipped whole, so a token in `stop` inside them does not end the skip
recover :: proc(parser: ^Parser, stop: bit_set[shared.TokenKind]) {
    m := start(parser)

    consumed := false
    depth := 0

    for !at(parser, ._EOF) {
        if depth == 0 && current(parser) in stop { break }

        #partial switch current(parser) {
            case ._Paren_Open, ._Brace_Open, ._Bracket_Open:
                depth += 1
            case ._Paren_Close, ._Brace_Close, ._Bracket_Close:
                if depth > 0 { depth -= 1 }
        }

        bump(parser)

        consumed = true
    }

    if consumed { _ = complete(parser, m, ._Error) }
    else { abandon(parser, m) }
}
