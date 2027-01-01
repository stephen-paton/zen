package zen0__parser

// Parses `.name` into the current node, returning the shape of the name (a value, if the name is missing)
parse_member_step :: proc(parser: ^Parser) -> (shape: ExpressionShape) {
    bump(parser)

    shape = ._Value

    if is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value) {
        if is_at(parser, ._Identifier_Type) { shape = ._Type }

        name := start(parser)

        bump(parser)

        _ = complete(parser, name, ._Name_Referenced)
    }
    else { record_expected(parser, categories = { ._Name }) }

    return
}
