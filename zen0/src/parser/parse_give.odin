package zen0__parser

// Parses a give (`@give value`, or `@give $_name value` with a label), the whole line that leaves the nearest block
// whose value is used (or the block the label names) with `value`
//
// A label directly after `@give` is always the block to leave, never the start of the value (so `@give $_a @block { }`
// leaves `$_a` with an unlabelled block)
parse_give :: proc(parser: ^Parser) {
    give := start_node(parser)

    consume_next_significant_token(parser)

    if is_at(parser, ._Comptime_Label) {
        label := start_node(parser)

        consume_next_significant_token(parser)

        _ = finish_node(parser, label, ._Label_Referenced)
    }

    if _, _, is_intact := parse_expression(parser); !is_intact { wrap_in_error_node_until(parser, BLOCK_LINE_RECOVERY) }

    _ = finish_node(parser, give, ._Give)
}
