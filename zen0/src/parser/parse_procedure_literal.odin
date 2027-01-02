package zen0__parser

// Parses a signature (`(name : Type, name : Type, ) -> Type`, or without the `-> Type` when it has no result), and the
// procedure literal it begins when a body follows it (`... @do { ... }`), each parameter a declaration (finished as a
// `_Declaration`)
//
// Parameters are separated by commas (with an optional trailing comma), and newlines between parameters and around
// commas mean nothing, but a parameter ends with its line (as an argument does), and without a `)` the parameters end
// at the first token that can't continue them (as a list's items do)
//
// Newlines between the `)` and the `->`, or between the signature and the `@do`, mean nothing (each always follows what
// comes before it), unless a blank line lies among them
//
// A `->` with nothing that can begin a type after it is reported as a missing type (and no `_Result` is finished)
//
// Anything after the signature that begins an expression but can't continue one is reported as a missing `->` or
// `@do`, and everything up to the `@do` (or the end of the line) is wrapped in an `_Error` node, so a body after it
// still parses
parse_procedure_literal :: proc(parser: ^Parser) -> (finished: FinishedMarker) {
    signature := start_node(parser)

    consume_next_significant_token(parser)

    outer_bound := enter_delimited_region(parser, is_block = false)

    outer_is_ignoring_newlines := parser.is_ignoring_newlines

    parser.is_ignoring_newlines = false

    skip_list_newlines(parser, ._Delimiter_Closer_Paren, DELIMITER_CLOSERS)

    for (get_next_significant_token_kind(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !is_at(parser, ._EOF) && !is_at(parser, ._Newline) {
        is_name := is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value)

        if is_at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) { parse_declaration(parser, LIST_ITEM_RECOVERY) }
        else {
            record_expected(parser, categories = { ._Parameter })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, ._Delimiter_Closer_Paren, DELIMITER_CLOSERS)

        if (get_next_significant_token_kind(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || is_at(parser, ._EOF) || is_at(parser, ._Newline) { break }

        if !is_at(parser, ._Comma) {
            record_expected(parser, tokens = { ._Comma, ._Delimiter_Closer_Paren })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Delimiter_Closer_Paren, DELIMITER_CLOSERS)

            if !is_at(parser, ._Comma) { break }
        }

        consume_next_significant_token(parser)
        skip_list_newlines(parser, ._Delimiter_Closer_Paren, DELIMITER_CLOSERS)
    }

    if is_at(parser, ._Delimiter_Closer_Paren) { consume_next_significant_token(parser) }

    leave_delimited_region(parser, outer_bound)

    parser.is_ignoring_newlines = outer_is_ignoring_newlines

    skip_newlines_before(parser, { ._Minus_GreaterThan })

    has_result := is_at(parser, ._Minus_GreaterThan)

    if has_result {
        consume_next_significant_token(parser)

        if is_expression_start(get_next_significant_token_kind(parser)) && get_next_significant_token_kind(parser) not_in RANGE_OPERATORS {
            result := start_node(parser)

            if type_value, _, type_is_intact := parse_expression(parser); type_is_intact { settle_blank(parser, type_value, ._Infer) }
            else { wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY) }

            _ = finish_node(parser, result, ._Result)
        }
        else {
            record_expected(parser, categories = { ._Type })
            wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY)
        }
    }

    finished = finish_node(parser, signature, ._Signature)

    // newlines before a `@do` belong to the literal, not to its signature
    offset := 0

    for peek(parser, offset) == ._Newline { offset += 1 }

    has_body := peek(parser, offset) == ._Keyword_Do && !is_blank_line_ahead(parser, offset)
    is_stray := is_expression_start(get_next_significant_token_kind(parser)) && get_next_significant_token_kind(parser) not_in INFIX_TOKENS

    if !has_body && !is_stray { return }

    literal := start_parent_node(parser, finished)

    skip_newlines_before(parser, { ._Keyword_Do })

    if is_stray {
        if has_result { record_expected(parser, tokens = { ._Keyword_Do }) }
        else { record_expected(parser, tokens = { ._Minus_GreaterThan, ._Keyword_Do }) }

        wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY)
    }

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }

    finished = finish_node(parser, literal, ._Literal_Procedure)

    return
}
