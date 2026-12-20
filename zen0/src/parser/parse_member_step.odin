package zen0__parser

import "../shared"

// Parse `.name` into the current node, returning the shape of the name (a value, if the name is missing)
parse_member_step :: proc(parser: ^Parser) -> (shape: ExpressionShape) {
    bump(parser)

    shape = ._Value

    if at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value) {
        if at(parser, ._Identifier_Type) { shape = ._Type }

        name := start(parser)

        bump(parser)

        _ = complete(parser, name, ._Name_Referenced)
    } else { error(parser, shared.Problem_Expected { categories = { ._Name } }) }

    return
}
