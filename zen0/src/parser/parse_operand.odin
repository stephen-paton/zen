package zen0__parser

// Parses an operand of an operator (a primary with any postfix steps), or a construction
//
// Anything that may be a type, followed by the start of another expression, is a construction (`T val`), where the
// value runs up to any range or comparison, arithmetic operators included (so `T x.y` is `T (x.y)`, `T x + y` is
// `T (x + y)`, `T x < y` is `(T x) < y`, and `A B c` is `A (B c)`)
//
// A construction may itself be a type, so the result keeps constructing (`A b c` is `(A b) c`)
//
// A range operator never begins the value of a construction (a construction takes only arithmetic), so `T..<n` is a
// range from `T`
//
// Something that may be either a type or a value, followed by `-`, `-%` or `-|`, makes the expression unsettled, and
// the rest of it is parsed ungrouped (see `parse_arithmetic`)
parse_operand :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool, unsettled: bool) {
    finished, shape, is_intact = parse_postfix(parser)

    if !is_intact { return }

    for shape != ._Value && is_expression_start(get_next_significant_token_kind(parser)) {
        if get_next_significant_token_kind(parser) in RANGE_OPERATORS { break }

        if shape == ._Unsettled && get_next_significant_token_kind(parser) in PREFIX_OPERATORS {
            is_intact = parse_unsettled_rest(parser)
            unsettled = true

            return
        }

        construction := start_parent_node(parser, finished)

        parse_arithmetic(parser)

        finished = finish_node(parser, construction, ._Construction)
        shape = ._Unsettled
    }

    return
}
