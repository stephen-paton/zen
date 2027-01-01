package zen0__parser

import "../shared"

// Parses arithmetic or a range, and any comparisons joining them
//
// Comparisons bind looser than every arithmetic operator and every range, and a run of them is one
// `_Operation_Binary_Comparison` node (so `a < b <= c` is a single chain, which holds where every neighbouring pair
// does)
parse_comparison :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_range(parser)

    if !ok || current_kind(parser) not_in COMPARISON_OPERATORS { return }

    comparison := precede(parser, completed)

    for {
        if current_kind(parser) not_in COMPARISON_OPERATORS { break }

        bump(parser)

        if _, _, operand_ok := parse_range(parser); !operand_ok {
            ok = false

            break
        }
    }

    completed = complete(parser, comparison, ._Operation_Binary_Comparison)
    shape = ._Value

    return
}

// The operators that compare their operands (`==`, `!=`, `<`, `<=`, `>` and `>=`)
@(private="file")
COMPARISON_OPERATORS :: bit_set[shared.TokenKind] { ._Equals_Equals, ._Bang_Equals, ._LessThan, ._LessThan_Equals, ._GreaterThan, ._GreaterThan_Equals }
