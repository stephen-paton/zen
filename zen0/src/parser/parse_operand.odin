package zen0__parser

// Parses an operand of an operator (a primary with any postfix steps), or a construction
//
// Anything that may be a type, followed by the start of another expression, is a construction (`T val`), where the
// value runs up to any comparison, arithmetic operators included (so `T x.y` is `T (x.y)`, `T x + y` is `T (x + y)`,
// `T x < y` is `(T x) < y`, and `A B c` is `A (B c)`)
//
// A construction may itself be a type, so the result keeps constructing (`A b c` is `(A b) c`)
//
// Something that may be either a type or a value, followed by `-`, `-%` or `-|`, makes the expression unsettled, and
// the rest of it is parsed ungrouped (see `parse_arithmetic`)
//
// In a condition, `@do` or a label never begins a value (it begins the body instead)
parse_operand :: proc(parser: ^Parser, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool, unsettled: bool) {
    completed, shape, ok = parse_postfix(parser)

    if !ok { return }

    for shape != ._Value && is_expression_start(current(parser)) && !(in_condition && (at(parser, ._Keyword_Do) || at(parser, ._Comptime_Label))) {
        if shape == ._Unsettled && current(parser) in PREFIX_OPERATORS {
            ok = parse_unsettled_rest(parser, in_condition)
            unsettled = true

            return
        }

        construction := precede(parser, completed)

        parse_arithmetic(parser, in_condition)

        completed = complete(parser, construction, ._Construction)
        shape = ._Unsettled
    }

    return
}
