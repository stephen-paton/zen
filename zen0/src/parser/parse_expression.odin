package zen0__parser

// Parses an expression
//
// Anything that may be a type, followed by the start of another expression, is a construction (`T val`), where the
// value is itself a whole expression (so `T x.y` is `T (x.y)`, and `A B c` is `A (B c)`)
//
// A construction may itself be a type, so the result keeps constructing (`A b c` is `(A b) c`)
//
// In a condition, `@do` never begins a value (it begins the body instead)
parse_expression :: proc(parser: ^Parser, in_condition := false) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_postfix(parser)

    if !ok { return }

    for shape != ._Value && is_expression_start(current(parser)) && !(in_condition && at(parser, ._Keyword_Do)) {
        construction := precede(parser, completed)

        parse_expression(parser, in_condition)

        completed = complete(parser, construction, ._Construction)
        shape = ._Unsettled
    }

    return
}
