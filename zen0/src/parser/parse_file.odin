package zen0__parser

// Parse a whole file (declarations, one per line, with any number of blank lines around them)
parse_file :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    file := start(parser)

    skip_newlines(parser)

    for !at(parser, ._EOF) {
        if at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value) { parse_declaration(parser) }
        else {
            error(parser, "expected a declaration")
            recover(parser, { ._Newline })
        }

        if !at(parser, ._Newline) && !at(parser, ._EOF) {
            error(parser, "expected a newline")
            recover(parser, { ._Newline })
        }

        skip_newlines(parser)
    }

    completed = complete(parser, file, ._File)

    return
}
