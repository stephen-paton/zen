package zen0__parser

// Parse a name (an identifier, or `@`) or a brace literal
//
// Reports an error without consuming anything if the next token cannot begin an expression
parse_primary :: proc(parser: ^Parser) -> (completed: CompletedMarker, is_type: bool, ok: bool) {
    if at(parser, ._Brace_Open) {
        completed = parse_brace_literal(parser)
        ok = true

        return
    }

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
