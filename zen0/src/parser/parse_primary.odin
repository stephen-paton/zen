package zen0__parser

// Parse a name (an identifier, or `@`)
//
// Reports an error without consuming anything if the next token cannot begin an expression
parse_primary :: proc(parser: ^Parser) -> (completed: CompletedMarker, is_type: bool, ok: bool) {
    if !is_expression_start(current(parser)) {
        error(parser, "expected an expression")

        return
    }

    is_type = at(parser, ._Identifier_Type)

    name := start(parser)

    bump(parser)

    completed = complete(parser, name, ._Name)
    ok = true

    return
}
