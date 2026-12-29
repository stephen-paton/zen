package zen0__parser

// Parses an interpolation (`@(expression)`), reading only as far as the lexer let it run (its `)`, or the end of its
// line)
//
// It holds one expression, so anything else before its end is an error (wrapped up to that end), and a missing `)` was
// reported by the lexer, so it isn't reported again
parse_interpolation :: proc(parser: ^Parser) {
    interpolation := start(parser)
    outer_end_pos := parser.end_pos

    parser.end_pos = interpolation_end(parser)

    bump(parser)

    if _, _, ok := parse_expression(parser); !ok { recover(parser, {}) }

    if !at(parser, ._EOF) {
        error_expected(parser, tokens = { ._Interpolation_Closer })
        recover(parser, {})
    }

    parser.end_pos = outer_end_pos

    if at(parser, ._Interpolation_Closer) { bump(parser) }

    _ = complete(parser, interpolation, ._Interpolation)
}
