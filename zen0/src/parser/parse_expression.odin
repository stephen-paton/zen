package zen0__parser

// Parse an expression
//
// A type-shaped expression followed by the start of another expression is a construction (`T val`),
// where the value is itself a whole expression (so `A B c` is `A (B c)`)
//
// In a condition, a type-shaped expression followed by `@do` is not a construction (the `@do` begins the body instead)
parse_expression :: proc(parser: ^Parser, in_condition := false) -> (completed: CompletedMarker, ok: bool) {
    ends_in_type: bool

    completed, ends_in_type, ok = parse_postfix(parser)

    if !ok { return }

    if ends_in_type && is_expression_start(current(parser)) && !(in_condition && at(parser, ._Keyword_Do)) {
        construction := precede(parser, completed)

        parse_expression(parser, in_condition)

        completed = complete(parser, construction, ._Construction)
    }

    return
}
