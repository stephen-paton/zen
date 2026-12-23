package zen0__parser

// Parses arithmetic, and any comparisons joining it
//
// Comparisons bind looser than every arithmetic operator, and a run of them is one `_Operation_Binary_Comparison` node
// (so `a < b <= c` is a single chain, which holds where every neighbouring pair does)
parse_comparison :: proc(parser: ^Parser, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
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
