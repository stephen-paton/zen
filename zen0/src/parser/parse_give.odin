package zen0__parser

// Parses a give (`@give value`, or `@give $_name value` with a label), the whole line that leaves the nearest block
// whose value is used (or the block the label names) with `value`
//
// A label directly after `@give` is always the block to leave, never the start of the value (so `@give $_a @block { }`
// leaves `$_a` with an unlabelled block)
parse_give :: proc(parser: ^Parser) {
    give := start(parser)

    bump(parser)

    if is_at(parser, ._Comptime_Label) {
        label := start(parser)

        bump(parser)

        _ = complete(parser, label, ._Label_Referenced)
    }

    if _, _, ok := parse_expression(parser); !ok { recover(parser, BLOCK_LINE_RECOVERY) }

    _ = complete(parser, give, ._Give)
}
