package zen0__parser

// Parses comparisons joined by any number of `@and` and `@or` that bind at least as tightly as `min_power`, each with
// the comparison after it
//
// `@and` binds tighter than `@or` (so `a @or b @and c` is `a @or (b @and c)`), and both group from the left
parse_logic :: proc(parser: ^Parser, min_power: int) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool) {
    finished, shape, is_intact = parse_comparison(parser)

    if !is_intact { return }

    for {
        power: int

        #partial switch get_next_significant_token_kind(parser) {
            case ._Keyword_Or:
                power = 1
            case ._Keyword_And:
                power = 2
        }

        if power == 0 || power < min_power { break }

        consume_next_significant_token(parser)

        _, _, right_is_intact := parse_logic(parser, power + 1)

        operation := start_parent_node(parser, finished)

        finished = finish_node(parser, operation, ._Operation_Binary_Logic)
        shape = ._Value

        if !right_is_intact {
            is_intact = false

            return
        }
    }

    return
}
