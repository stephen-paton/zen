package zen0__parser

// Parses an operand, or a prefix operator (`-`, `-%`, `-|` or `!`) followed by what it applies to
//
// An arithmetic prefix operator binds looser than `**` and tighter than every other binary operator, so `-a ** b` is
// `-(a ** b)` and `-a * b` is `(-a) * b`
//
// `!` applies to all the arithmetic after it, wherever it appears, so `!a + b` is `!(a + b)`, `x + !y * z` is
// `x + !(y * z)`, and `!a == b` is `(!a) == b`
parse_prefix :: proc(parser: ^Parser, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool, unsettled: bool) {
    if at(parser, ._Bang) {
        operation := start(parser)

        bump(parser)

        _, _, ok = parse_arithmetic(parser, in_condition)

        completed = complete(parser, operation, ._Operation_Prefix_Logic)
        shape = ._Value

        return
    }

    if current(parser) not_in PREFIX_OPERATORS {
        completed, shape, ok, unsettled = parse_operand(parser, in_condition)

        return
    }

    operation := start(parser)

    bump(parser)

    _, _, ok, unsettled = parse_binary(parser, POWER_BINDING, in_condition)

    if unsettled {
        abandon(parser, operation)

        return
    }

    completed = complete(parser, operation, ._Operation_Prefix_Arithmetic)
    shape = ._Value

    return
}
