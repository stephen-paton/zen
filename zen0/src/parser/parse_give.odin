package zen0__parser

// Parses a give (`@give value`), the whole line that leaves the innermost block with `value`
parse_give :: proc(parser: ^Parser) {
    give := start(parser)

    bump(parser)

    if _, _, ok := parse_expression(parser); !ok { recover(parser, BLOCK_LINE_RECOVERY) }

    _ = complete(parser, give, ._Give)
}
