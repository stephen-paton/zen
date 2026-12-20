package zen0__parser

// Wrap everything up to the next `,` or `}` of the current brace literal in an `_Error` node
//
// Nested braces and brackets are skipped whole, so a `,` or `}` inside them does not stop the skip
recover_brace_item :: proc(parser: ^Parser) {
    m := start(parser)

    consumed := false
    depth := 0

    for !at(parser, ._EOF) {
        if depth == 0 && (at(parser, ._Comma) || at(parser, ._Brace_Close)) { break }

        #partial switch current(parser) {
            case ._Brace_Open, ._Bracket_Open:
                depth += 1
            case ._Brace_Close, ._Bracket_Close:
                if depth > 0 { depth -= 1 }
        }

        bump(parser)

        consumed = true
    }

    if consumed { _ = complete(parser, m, ._Error) }
    else { abandon(parser, m) }
}
