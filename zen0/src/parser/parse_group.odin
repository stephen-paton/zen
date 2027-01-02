package zen0__parser

// Parses a group (`(expression)`), which takes the shape of the expression inside it
//
// The condition rule does not reach inside, and newlines anywhere inside it mean nothing (so its expression can run
// across lines however it likes)
//
// A group holds one expression, so anything else before its `)` is an error (wrapped up to the `)`, or, without a `)`,
// left to what is around the group, which ends there)
parse_group :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape) {
    group := start_node(parser)

    consume_next_significant_token(parser)

    outer_bound := enter_delimited_region(parser, is_block = false)

    outer_is_ignoring_newlines := parser.is_ignoring_newlines

    parser.is_ignoring_newlines = true

    shape = ._Value

    if _, inner_shape, is_intact := parse_expression(parser); is_intact { shape = inner_shape }
    else { wrap_in_error_node_until(parser, {}) }

    if !is_at(parser, ._Delimiter_Closer_Paren) && !is_at(parser, ._EOF) {
        record_expected(parser, tokens = { ._Delimiter_Closer_Paren })

        if !is_in_unclosed_inline_region(parser) { wrap_in_error_node_until(parser, {}) }
    }

    if is_at(parser, ._Delimiter_Closer_Paren) { consume_next_significant_token(parser) }

    leave_delimited_region(parser, outer_bound)

    parser.is_ignoring_newlines = outer_is_ignoring_newlines

    finished = finish_node(parser, group, ._Group)

    return
}
