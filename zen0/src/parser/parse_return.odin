package zen0__parser

// Parses a return (`@return value`, or a bare `@return`), the whole line that leaves the procedure with `value` (or
// with nothing, when it has no result)
//
// It is bare when nothing that can begin an expression follows it on its line
parse_return :: proc(parser: ^Parser) {
    ret := start_node(parser)

    consume_next_significant_token(parser)

    if is_expression_start(get_next_significant_token_kind(parser)) {
        if _, _, is_intact := parse_expression(parser); !is_intact { wrap_in_error_node_until(parser, BLOCK_LINE_RECOVERY) }
    }

    _ = finish_node(parser, ret, ._Return)
}
