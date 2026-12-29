package zen0__parser

// Parses a brace literal (`{ item, item, }`)
//
// Items are separated by commas (with an optional trailing comma), and newlines between items and around commas mean
// nothing
//
// An item ends with its line, so a line starting with an infix token doesn't continue it (`{ 1` then a line `-2 }` is an
// error, not `{ 1 - 2 }`); a group around an item lets it run across lines
parse_brace_literal :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    // the closers that end the literal (its own `}`, or an enclosing `)` or `]` when the `}` is missing)
    end := BRACE_ITEM_RECOVERY - { ._Comma }
    literal := start(parser)

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, ._Brace_Close, end)

    for (current(parser) not_in end || is_at_ignored_closer(parser)) && !at(parser, ._EOF) && !at(parser, ._Newline) {
        if is_expression_start(current(parser)) {
            item := start(parser)

            parse_expression(parser)

            _ = complete(parser, item, ._Unsettled_BraceItem)
        }
        else {
            error_expected(parser, categories = { ._Item })
            recover(parser, BRACE_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, ._Brace_Close, end)

        if (current(parser) in end && !is_at_ignored_closer(parser)) || at(parser, ._EOF) || at(parser, ._Newline) { break }

        if !at(parser, ._Comma) {
            error_expected(parser, tokens = { ._Comma, ._Brace_Close })
            recover(parser, BRACE_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Brace_Close, end)

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_list_newlines(parser, ._Brace_Close, end)
    }

    if at(parser, ._Brace_Close) { bump(parser) }
    else { error_expected(parser, tokens = { ._Brace_Close }, is_past_newlines = true) }

    leave_bracket(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, literal, ._Literal_Brace)

    return
}
