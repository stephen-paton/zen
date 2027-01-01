package zen0__parser

// Parses a group (`(expression)`), which takes the shape of the expression inside it
//
// The condition rule does not reach inside, and newlines anywhere inside it mean nothing (so its expression can run
// across lines however it likes)
//
// A group holds one expression, so anything else before its `)` is an error (wrapped up to the `)`, or, without a `)`,
// left to what is around the group, which ends there)
parse_group :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape) {
    group := start(parser)

    bump(parser)

    outer_bound := enter_delimited(parser, is_block = false)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = true

    shape = ._Value

    if _, inner_shape, ok := parse_expression(parser); ok { shape = inner_shape }
    else { recover(parser, {}) }

    if !is_at(parser, ._Delimiter_Closer_Paren) && !is_at(parser, ._EOF) {
        record_expected(parser, tokens = { ._Delimiter_Closer_Paren })

        if !is_in_unclosed_inline_region(parser) { recover(parser, {}) }
    }

    if is_at(parser, ._Delimiter_Closer_Paren) { bump(parser) }

    leave_delimited(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, group, ._Group)

    return
}
