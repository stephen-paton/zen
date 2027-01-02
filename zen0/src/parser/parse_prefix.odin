package zen0__parser

// Parses an operand, or a prefix operator (`-`, `-%`, `-|` or `!`) followed by what it applies to
//
// An arithmetic prefix operator binds looser than `**` and tighter than every other binary operator, so `-a ** b` is
// `-(a ** b)` and `-a * b` is `(-a) * b`
//
// `!` applies to all the arithmetic after it, wherever it appears, so `!a + b` is `!(a + b)`, `x + !y * z` is
// `x + !(y * z)`, and `!a == b` is `(!a) == b`
parse_prefix :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool, unsettled: bool) {
    if is_at(parser, ._Bang) {
        operation := start_node(parser)

        consume_next_significant_token(parser)

        _, _, is_intact = parse_arithmetic(parser)

        finished = finish_node(parser, operation, ._Operation_Prefix_Logic)
        shape = ._Value

        return
    }

    if get_next_significant_token_kind(parser) not_in PREFIX_OPERATORS {
        finished, shape, is_intact, unsettled = parse_operand(parser)

        return
    }

    operation := start_node(parser)

    consume_next_significant_token(parser)

    _, _, is_intact, unsettled = parse_binary(parser, POWER_BINDING)

    if unsettled {
        abandon_node(parser, operation)

        return
    }

    finished = finish_node(parser, operation, ._Operation_Prefix_Arithmetic)
    shape = ._Value

    return
}
