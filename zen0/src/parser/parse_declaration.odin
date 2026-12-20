package zen0__parser

import "../shared"

// Parse a declaration (`[@mut] name : [Type] : value`, `[@mut] name : [Type] = value` or `[@mut] name : Type`)
//
// On an error, everything up to the next token in `stop` is wrapped in an `_Error` node inside the declaration
parse_declaration :: proc(parser: ^Parser, stop: bit_set[shared.TokenKind]) -> (completed: CompletedMarker) {
    declaration := start(parser)

    if at(parser, ._Keyword_Mut) { bump(parser) }

    if !at(parser, ._Identifier_Type) && !at(parser, ._Identifier_Value) {
        error(parser, shared.Problem_Expected { categories = { ._Name } })
        recover(parser, stop)

        completed = complete(parser, declaration, ._Declaration)

        return
    }

    name := start(parser)

    bump(parser)

    _ = complete(parser, name, ._Name_Declared)

    if !at(parser, ._Colon) {
        error(parser, shared.Problem_Expected { tokens = { ._Colon } })
        recover(parser, stop)

        completed = complete(parser, declaration, ._Declaration)

        return
    }

    bump(parser)

    has_type := is_expression_start(current(parser))

    if has_type {
        type := start(parser)

        if type_value, _, ok := parse_expression(parser); ok { settle_blank(parser, type_value, ._Infer) }

        _ = complete(parser, type, ._TypeAnnotation)
    }

    if !at(parser, ._Colon) && !at(parser, ._Equals) {
        if has_type {
            completed = complete(parser, declaration, ._Declaration)

            return
        }

        error(parser, shared.Problem_Expected { tokens = { ._Colon, ._Equals }, categories = { ._Type } })
        recover(parser, stop)

        completed = complete(parser, declaration, ._Declaration)

        return
    }

    bump(parser)

    if _, _, ok := parse_expression(parser); !ok { recover(parser, stop) }

    completed = complete(parser, declaration, ._Declaration)

    return
}
