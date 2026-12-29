package zen0__parser

// Parses a procedure literal (`(name : Type, name : Type, ) -> Type @do { ... }`, or without the `-> Type` when it has
// no result), each parameter a declaration (completed as a `_Declaration`)
//
// Parameters are separated by commas (with an optional trailing comma), and newlines between parameters and around
// commas mean nothing, but a parameter ends with its line (as an argument does)
//
// Newlines between the `)` and the `->`, or between the signature and the `@do`, mean nothing (each always follows what
// comes before it), unless a blank line lies among them
//
// A `->` with nothing that can begin a type after it is reported as a missing type (and no `_Result` is completed)
//
// On an error in the signature, everything up to the `@do` (or the end of the line) is wrapped in an `_Error` node, so
// the body still parses (a missing `@do` is reported only if nothing before it was)
parse_procedure_literal :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    literal := start(parser)

    // the closers that end the parameters (their own `)`, or an enclosing `}` or `]` when the `)` is missing)
    end := PAREN_ITEM_RECOVERY - { ._Comma }

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, ._Paren_Close, end)

    ok := true

    for (current(parser) not_in end || is_at_ignored_closer(parser)) && !at(parser, ._EOF) && !at(parser, ._Newline) {
        is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

        if at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) { parse_declaration(parser, PAREN_ITEM_RECOVERY) }
        else {
            error_expected(parser, categories = { ._Parameter })
            recover(parser, PAREN_ITEM_RECOVERY)

            ok = false
        }

        skip_list_newlines(parser, ._Paren_Close, end)

        if (current(parser) in end && !is_at_ignored_closer(parser)) || at(parser, ._EOF) || at(parser, ._Newline) { break }

        if !at(parser, ._Comma) {
            error_expected(parser, tokens = { ._Comma, ._Paren_Close })
            recover(parser, PAREN_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Paren_Close, end)

            ok = false

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_list_newlines(parser, ._Paren_Close, end)
    }

    if at(parser, ._Paren_Close) { bump(parser) }
    else {
        error_expected(parser, tokens = { ._Paren_Close }, is_past_newlines = true)

        ok = false
    }

    leave_bracket(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    skip_newlines_before(parser, { ._Minus_GreaterThan, ._Keyword_Do })

    has_result := at(parser, ._Minus_GreaterThan)

    if has_result {
        bump(parser)

        if is_expression_start(current(parser)) && current(parser) not_in RANGE_OPERATORS {
            result := start(parser)

            if type_value, _, type_ok := parse_expression(parser); type_ok { settle_blank(parser, type_value, ._Infer) }
            else {
                recover(parser, IF_BRANCH_RECOVERY)

                ok = false
            }

            _ = complete(parser, result, ._Result)
        }
        else {
            error_expected(parser, categories = { ._Type })
            recover(parser, IF_BRANCH_RECOVERY)

            ok = false
        }

        skip_newlines_before(parser, { ._Keyword_Do })
    }

    if !at(parser, ._Keyword_Do) {
        if ok && has_result { error_expected(parser, tokens = { ._Keyword_Do }) }
        else if ok { error_expected(parser, tokens = { ._Minus_GreaterThan, ._Keyword_Do }) }

        recover(parser, IF_BRANCH_RECOVERY)
    }

    if at(parser, ._Keyword_Do) { parse_block(parser) }

    completed = complete(parser, literal, ._Literal_Procedure)

    return
}
