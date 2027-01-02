package zen0__parser

// Parses `.name` into the current node, returning the shape of the name (a value, if the name is missing)
parse_member_step :: proc(parser: ^Parser) -> (shape: ExpressionShape) {
    consume_next_significant_token(parser)

    shape = ._Value

    if is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value) {
        if is_at(parser, ._Identifier_Type) { shape = ._Type }

        name := start_node(parser)

        consume_next_significant_token(parser)

        _ = finish_node(parser, name, ._Name_Referenced)
    }
    else { record_expected(parser, categories = { ._Name }) }

    return
}
