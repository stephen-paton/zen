package zen0__parser

import "../shared"

// Parses arithmetic, and any range it is an end of (`a..<b`, `a..=b`, `a..`, `..<b`, `..=b` or `..`)
//
// A range binds looser than every arithmetic operator and tighter than every comparison, so `0..<n + 1` is
// `0..<(n + 1)` and `i == 0..<n` is `i == (0..<n)`
//
// `..` never takes an end after it (so `0..` stops before whatever follows), and `..<` and `..=` always do
//
// A range can't be an end of another range, so a range operator after a range is reported (once, however many follow),
// and the range before it is taken as its start (as though it were grouped), so the rest of the line still parses
parse_range :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool) {
    range: Marker

    if get_next_significant_token_kind(parser) in RANGE_OPERATORS {
        range = start_node(parser)
        is_intact = true
    }
    else {
        finished, shape, is_intact = parse_arithmetic(parser)

        if !is_intact || get_next_significant_token_kind(parser) not_in RANGE_OPERATORS { return }

        range = start_parent_node(parser, finished)
    }

    is_chained := false

    for {
        operator := get_next_significant_token_kind(parser)

        consume_next_significant_token(parser)

        if operator != ._Dot_Dot { _, _, is_intact = parse_arithmetic(parser) }

        finished = finish_node(parser, range, ._Range)
        shape = ._Value

        if !is_intact || get_next_significant_token_kind(parser) not_in RANGE_OPERATORS { return }

        range = start_parent_node(parser, finished)

        if !is_chained {
            token_index := parser.significant_token_indices[parser.pos]

            record_error(parser, shared.Diagnostic_RangeChained { token_index = token_index }, token_index)

            is_chained = true
        }
    }
}
