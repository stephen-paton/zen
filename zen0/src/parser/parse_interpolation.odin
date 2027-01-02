package zen0__parser

import "../shared"

// Parses an interpolation (`@(expression)`), reading only as far as the lexer let it run (its `)`, or the end of its
// line)
//
// It holds one expression, so anything else before its end is an error (wrapped up to that end), and a missing `)` was
// reported by the lexer, so it isn't reported again
parse_interpolation :: proc(parser: ^Parser) {
    interpolation := start_node(parser)
    outer_end_pos := parser.end_pos

    parser.end_pos = find_interpolation_end(parser)

    consume_next_significant_token(parser)

    if _, _, is_intact := parse_expression(parser); !is_intact { wrap_in_error_node_until(parser, {}) }

    if !is_at(parser, ._EOF) {
        record_expected(parser, tokens = { ._Interpolation_Closer })
        wrap_in_error_node_until(parser, {})
    }

    parser.end_pos = outer_end_pos

    if is_at(parser, ._Interpolation_Closer) { consume_next_significant_token(parser) }

    _ = finish_node(parser, interpolation, ._Interpolation)
}

// Finds where the interpolation whose `@(` is the next significant token ends, as an index into
// `significant_token_indices`
//
// It ends at its own `)`, or (if the lexer closed it at the end of its line) at the first significant token after that
// line
@(private="file")
find_interpolation_end :: proc(parser: ^Parser) -> (end_pos: shared.SignificantTokenIndex) {
    stop_index := parser.significant_token_indices[parser.pos] + 1
    depth := 0

    for ; ; stop_index += 1 {
        kind := parser.token_list[stop_index].kind

        if kind == ._Newline || kind == ._EOF { break }

        if kind == ._Interpolation_Opener { depth += 1 }
        else if kind == ._Interpolation_Closer {
            if depth == 0 { break }

            depth -= 1
        }
    }

    end_pos = parser.pos + 1

    for parser.significant_token_indices[end_pos] < stop_index { end_pos += 1 }

    return
}
