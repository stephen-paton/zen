package zen0__parser

import "../lexer"

// Parse one line of a block (a declaration, an assignment or an expression)
//
// A line starting with `@mut`, or with a name followed by `:`, is a declaration
parse_line :: proc(parser: ^Parser) {
    stop := bit_set[lexer.TokenKind] { ._Newline, ._Brace_Close }
    is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

    if at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) {
        parse_declaration(parser, stop)

        return
    }

    target, ok := parse_expression(parser)

    if !ok {
        recover(parser, stop)

        return
    }

    if !at(parser, ._Equals) { return }

    assignment := precede(parser, target)

    bump(parser)

    if _, value_ok := parse_expression(parser); !value_ok { recover(parser, stop) }

    _ = complete(parser, assignment, ._Assignment)
}
