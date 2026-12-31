package zen0__parser

// Returns whether the `(` at the parser's position opens a signature (and any procedure literal it begins) rather than
// a group, which it does when the next significant token past it (and past any newlines) is `)` or `@mut`, or a name
// followed by `:`
//
// None of those can begin a group (a group holds one expression, and `name :` only ever begins a declaration)
is_procedure_literal_ahead :: proc(parser: ^Parser) -> (is: bool) {
    offset := 1

    for peek(parser, offset) == ._Newline { offset += 1 }

    next := peek(parser, offset)

    if next == ._Delimiter_Closer_Paren || next == ._Keyword_Mut {
        is = true

        return
    }

    is_name := next == ._Identifier_Type || next == ._Identifier_Value

    is = is_name && peek(parser, offset + 1) == ._Colon

    return
}
