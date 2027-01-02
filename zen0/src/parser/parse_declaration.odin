package zen0__parser

import "../shared"

// Parses a declaration (`[@mut] name : [Type] : value`, `[@mut] name : [Type] = value` or `[@mut] name : Type`)
//
// On an error, everything up to the next token in `stop` is wrapped in an `_Error` node inside the declaration
parse_declaration :: proc(parser: ^Parser, stop: bit_set[shared.TokenKind]) -> (finished: FinishedMarker) {
    declaration := start_node(parser)

    if is_at(parser, ._Keyword_Mut) { consume_next_significant_token(parser) }

    if !is_at(parser, ._Identifier_Type) && !is_at(parser, ._Identifier_Value) {
        record_expected(parser, categories = { ._Name })
        wrap_in_error_node_until(parser, stop)

        finished = finish_node(parser, declaration, ._Declaration)

        return
    }

    name := start_node(parser)

    consume_next_significant_token(parser)

    _ = finish_node(parser, name, ._Name_Declared)

    if !is_at(parser, ._Colon) {
        record_expected(parser, tokens = { ._Colon })
        wrap_in_error_node_until(parser, stop)

        finished = finish_node(parser, declaration, ._Declaration)

        return
    }

    consume_next_significant_token(parser)

    has_type := is_expression_start(get_next_significant_token_kind(parser))

    if has_type {
        type := start_node(parser)

        if type_value, _, is_intact := parse_expression(parser); is_intact { settle_blank(parser, type_value, ._Infer) }

        _ = finish_node(parser, type, ._TypeAnnotation)
    }

    if !is_at(parser, ._Colon) && !is_at(parser, ._Equals) {
        if has_type {
            finished = finish_node(parser, declaration, ._Declaration)

            return
        }

        record_expected(parser, tokens = { ._Colon, ._Equals }, categories = { ._Type })
        wrap_in_error_node_until(parser, stop)

        finished = finish_node(parser, declaration, ._Declaration)

        return
    }

    consume_next_significant_token(parser)

    if _, _, is_intact := parse_expression(parser); !is_intact { wrap_in_error_node_until(parser, stop) }

    finished = finish_node(parser, declaration, ._Declaration)

    return
}
