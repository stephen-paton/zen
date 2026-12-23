package zen0__parser

// Parses comparisons joined by any number of `@and` and `@or` that bind at least as tightly as `min_power`, each with
// the comparison after it
//
// `@and` binds tighter than `@or` (so `a @or b @and c` is `a @or (b @and c)`), and both group from the left
parse_logic :: proc(parser: ^Parser, min_power: int, in_condition: bool) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_comparison(parser, in_condition)

    if !ok { return }

    for {
        power: int

        #partial switch current(parser) {
            case ._Keyword_Or:
                power = 1
            case ._Keyword_And:
                power = 2
        }

        if power == 0 || power < min_power { break }

        bump(parser)

        _, _, right_ok := parse_logic(parser, power + 1, in_condition)

        operation := precede(parser, completed)

        completed = complete(parser, operation, ._Operation_Binary_Logic)
        shape = ._Value

        if !right_ok {
            ok = false

            return
        }
    }

    return
}
