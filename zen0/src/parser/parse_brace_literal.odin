package zen0__parser

// Parses a brace literal (`{ list item, list item, }`)
//
// List items are separated by commas (with an optional trailing comma), and newlines between list items and around
// commas mean nothing
//
// A list item ends with its line, so a line starting with an infix token doesn't continue it (`{ 1` then a line `-2 }`
// is an error, not `{ 1 - 2 }`); a group around a list item lets it run across lines
//
// Without a `}`, the literal ends at the first token that can't continue it (as a list does)
parse_brace_literal :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    literal := start(parser)

    bump(parser)

    outer_bound := enter_delimited(parser, is_block = false)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

    for (current_kind(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !is_at(parser, ._EOF) && !is_at(parser, ._Newline) {
        if is_expression_start(current_kind(parser)) {
            list_item := start(parser)

            parse_expression(parser)

            _ = complete(parser, list_item, ._Unsettled_BraceListItem)
        }
        else {
            record_expected(parser, categories = { ._ListItem })

            if is_in_unclosed_inline_region(parser) { break }

            recover(parser, LIST_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

        if (current_kind(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || is_at(parser, ._EOF) || is_at(parser, ._Newline) { break }

        if !is_at(parser, ._Comma) {
            record_expected(parser, tokens = { ._Comma, ._Delimiter_Closer_Brace })

            if is_in_unclosed_inline_region(parser) { break }

            recover(parser, LIST_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

            if !is_at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)
    }

    if is_at(parser, ._Delimiter_Closer_Brace) { bump(parser) }

    leave_delimited(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, literal, ._Literal_Brace)

    return
}
