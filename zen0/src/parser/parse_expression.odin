package zen0__parser

// Parses an expression
//
// Comparisons bind looser than every arithmetic operator, and a run of them is one `_Operation_Binary_Comparison` node
// (so `a < b <= c` is a single chain, which holds where every neighbouring pair does)
//
// In a condition, `@do` never begins a value (it begins the body instead)
parse_expression :: proc(parser: ^Parser, in_condition := false) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_arithmetic(parser, in_condition)

    if !ok || current(parser) not_in COMPARISON_OPERATORS { return }

    comparison := precede(parser, completed)

    for {
        if current(parser) not_in COMPARISON_OPERATORS { break }

        bump(parser)

        if _, _, operand_ok := parse_arithmetic(parser, in_condition); !operand_ok {
            ok = false

            break
        }
    }

    completed = complete(parser, comparison, ._Operation_Binary_Comparison)
    shape = ._Value

    return
}
