package zen0__parser

// Parses a signature (`(name : Type, name : Type, ) -> Type`, or without the `-> Type` when it has no result), and the
// procedure literal it begins when a body follows it (`... @do { ... }`), each parameter a declaration (completed as a
// `_Declaration`)
//
// Parameters are separated by commas (with an optional trailing comma), and newlines between parameters and around
// commas mean nothing, but a parameter ends with its line (as an argument does)
//
// Newlines between the `)` and the `->`, or between the signature and the `@do`, mean nothing (each always follows what
// comes before it), unless a blank line lies among them
//
// A `->` with nothing that can begin a type after it is reported as a missing type (and no `_Result` is completed)
//
// Anything after the signature that begins an expression but can't continue one is reported as a missing `->` or
// `@do`, and everything up to the `@do` (or the end of the line) is wrapped in an `_Error` node, so a body after it
// still parses
parse_procedure_literal :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    signature := start(parser)

    // the closers that end the parameters (their own `)`, or an enclosing `}` or `]` when the `)` is missing)
    end := PAREN_ITEM_RECOVERY - { ._Comma }

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, ._Paren_Close, end)

    for (current(parser) not_in end || is_at_ignored_closer(parser)) && !at(parser, ._EOF) && !at(parser, ._Newline) {
        is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

        if at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) { parse_declaration(parser, PAREN_ITEM_RECOVERY) }
        else {
            error_expected(parser, categories = { ._Parameter })
            recover(parser, PAREN_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, ._Paren_Close, end)

        if (current(parser) in end && !is_at_ignored_closer(parser)) || at(parser, ._EOF) || at(parser, ._Newline) { break }

        if !at(parser, ._Comma) {
            error_expected(parser, tokens = { ._Comma, ._Paren_Close })
            recover(parser, PAREN_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Paren_Close, end)

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_list_newlines(parser, ._Paren_Close, end)
    }

    if at(parser, ._Paren_Close) { bump(parser) }
    else { error_expected(parser, tokens = { ._Paren_Close }, is_past_newlines = true) }

    leave_bracket(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    skip_newlines_before(parser, { ._Minus_GreaterThan })

    has_result := at(parser, ._Minus_GreaterThan)

    if has_result {
        bump(parser)

        if is_expression_start(current(parser)) && current(parser) not_in RANGE_OPERATORS {
            result := start(parser)

            if type_value, _, type_ok := parse_expression(parser); type_ok { settle_blank(parser, type_value, ._Infer) }
            else { recover(parser, IF_BRANCH_RECOVERY) }

            _ = complete(parser, result, ._Result)
        }
        else {
            error_expected(parser, categories = { ._Type })
            recover(parser, IF_BRANCH_RECOVERY)
        }
    }

    completed = complete(parser, signature, ._Signature)

    // newlines before a `@do` belong to the literal, not to its signature
    offset := 0

    for peek(parser, offset) == ._Newline { offset += 1 }

    has_body := peek(parser, offset) == ._Keyword_Do && !is_blank_line_ahead(parser, offset)
    is_stray := is_expression_start(current(parser)) && current(parser) not_in INFIX_TOKENS

    if !has_body && !is_stray { return }

    literal := precede(parser, completed)

    skip_newlines_before(parser, { ._Keyword_Do })

    if is_stray {
        if has_result { error_expected(parser, tokens = { ._Keyword_Do }) }
        else { error_expected(parser, tokens = { ._Minus_GreaterThan, ._Keyword_Do }) }

        recover(parser, IF_BRANCH_RECOVERY)
    }

    if at(parser, ._Keyword_Do) { parse_block(parser) }

    completed = complete(parser, literal, ._Literal_Procedure)

    return
}
