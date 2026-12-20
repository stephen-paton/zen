package zen0__parser

// Parse a declaration (`name : [Type] : value`, `name : [Type] = value` or `name : Type`)
//
// On an error, the rest of the line is wrapped in an `_Error` node inside the declaration
parse_declaration :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    declaration := start(parser)
    name := start(parser)

    bump(parser)

    _ = complete(parser, name, ._Name)

    if !at(parser, ._Colon) {
        error(parser, "expected `:`")
        recover(parser, { ._Newline })

        completed = complete(parser, declaration, ._Declaration)

        return
    }

    bump(parser)

    has_type := is_expression_start(current(parser))

    if has_type {
        type := start(parser)

        parse_expression(parser)

        _ = complete(parser, type, ._TypeAnnotation)
    }

    if !at(parser, ._Colon) && !at(parser, ._Equals) {
        if has_type {
            completed = complete(parser, declaration, ._Declaration)

            return
        }

        error(parser, "expected a type, `:` or `=`")
        recover(parser, { ._Newline })

        completed = complete(parser, declaration, ._Declaration)

        return
    }

    bump(parser)

    if _, ok := parse_expression(parser); !ok { recover(parser, { ._Newline }) }

    completed = complete(parser, declaration, ._Declaration)

    return
}
