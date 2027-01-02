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
parse_brace_literal :: proc(parser: ^Parser) -> (finished: FinishedMarker) {
    literal := start_node(parser)

    consume_next_significant_token(parser)

    outer_bound := enter_delimited_region(parser, is_block = false)

    outer_is_ignoring_newlines := parser.is_ignoring_newlines

    parser.is_ignoring_newlines = false

    skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

    for (get_next_significant_token_kind(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !is_at(parser, ._EOF) && !is_at(parser, ._Newline) {
        if is_expression_start(get_next_significant_token_kind(parser)) {
            list_item := start_node(parser)

            parse_expression(parser)

            _ = finish_node(parser, list_item, ._Unsettled_BraceListItem)
        }
        else {
            record_expected(parser, categories = { ._ListItem })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

        if (get_next_significant_token_kind(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || is_at(parser, ._EOF) || is_at(parser, ._Newline) { break }

        if !is_at(parser, ._Comma) {
            record_expected(parser, tokens = { ._Comma, ._Delimiter_Closer_Brace })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
            skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)

            if !is_at(parser, ._Comma) { break }
        }

        consume_next_significant_token(parser)
        skip_list_newlines(parser, ._Delimiter_Closer_Brace, DELIMITER_CLOSERS)
    }

    if is_at(parser, ._Delimiter_Closer_Brace) { consume_next_significant_token(parser) }

    leave_delimited_region(parser, outer_bound)

    parser.is_ignoring_newlines = outer_is_ignoring_newlines

    finished = finish_node(parser, literal, ._Literal_Brace)

    return
}
