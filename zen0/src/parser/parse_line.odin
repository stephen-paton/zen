package zen0__parser

// Parses one line of a block (a declaration, an assignment or an expression)
//
// A line starting with `@mut`, or with a name followed by `:`, is a declaration
parse_line :: proc(parser: ^Parser) {
    is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

    if at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) {
        parse_declaration(parser, BLOCK_LINE_RECOVERY)

        return
    }

    target, _, ok := parse_expression(parser)

    if !ok {
        recover(parser, BLOCK_LINE_RECOVERY)

        return
    }

    if !at(parser, ._Equals) { return }

    settle_blank(parser, target, ._Discard)

    assignment := precede(parser, target)

    bump(parser)

    if _, _, value_ok := parse_expression(parser); !value_ok { recover(parser, BLOCK_LINE_RECOVERY) }

    _ = complete(parser, assignment, ._Assignment)
}
