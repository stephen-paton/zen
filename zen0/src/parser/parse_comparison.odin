package zen0__parser

import "../shared"

// Parses arithmetic or a range, and any comparisons joining them
//
// Comparisons bind looser than every arithmetic operator and every range, and a run of them is one
// `_Operation_Binary_Comparison` node (so `a < b <= c` is a single chain, which holds where every neighbouring pair
// does)
parse_comparison :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool) {
    finished, shape, is_intact = parse_range(parser)

    if !is_intact || get_next_significant_token_kind(parser) not_in COMPARISON_OPERATORS { return }

    comparison := start_parent_node(parser, finished)

    for {
        if get_next_significant_token_kind(parser) not_in COMPARISON_OPERATORS { break }

        consume_next_significant_token(parser)

        if _, _, operand_is_intact := parse_range(parser); !operand_is_intact {
            is_intact = false

            break
        }
    }

    finished = finish_node(parser, comparison, ._Operation_Binary_Comparison)
    shape = ._Value

    return
}

// The operators that compare their operands (`==`, `!=`, `<`, `<=`, `>` and `>=`)
@(private="file")
COMPARISON_OPERATORS :: bit_set[shared.TokenKind] { ._Equals_Equals, ._Bang_Equals, ._LessThan, ._LessThan_Equals, ._GreaterThan, ._GreaterThan_Equals }
