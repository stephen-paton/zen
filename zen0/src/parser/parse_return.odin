package zen0__parser

// Parses a return (`@return value`, or a bare `@return`), the whole line that leaves the procedure with `value` (or
// with nothing, when it has no result)
//
// It is bare when nothing that can begin an expression follows it on its line
parse_return :: proc(parser: ^Parser) {
    ret := start(parser)

    bump(parser)

    if is_expression_start(current_kind(parser)) {
        if _, _, ok := parse_expression(parser); !ok { recover(parser, BLOCK_LINE_RECOVERY) }
    }

    _ = complete(parser, ret, ._Return)
}
