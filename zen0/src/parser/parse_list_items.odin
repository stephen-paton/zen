package zen0__parser

import "../shared"

// Parses `( list item, list item, )` or `[ list item, list item, ]` (whichever `closer` ends), finishing each list
// item as a node of `kind`, and reporting a missing one as `category` (what it is, where its role is known)
//
// A list item is `value` or `name = value` (the name any single identifier), list items are separated by commas (with
// an optional trailing comma), and newlines between list items and around commas mean nothing
//
// Every `value` list item must come before the first `name = value` one, so a later one is reported (and still parsed)
//
// A `value` that is a bare `_` is given `blank_kind` (`_Infer` in a type application, where its role is known)
//
// A list item ends with its line, so a line starting with an infix token doesn't continue it (`f(1` then a line `-2)`
// is an error, not `f(1 - 2)`); a group around a list item lets it run across lines
//
// Without a closer, the list ends at the first token that can't continue it (reported, and left to what is around the
// list), since that is most likely where the closer was meant to go
parse_list_items :: proc(parser: ^Parser, closer: shared.TokenKind, kind: shared.NodeKind, category: shared.ExpectedCategory, blank_kind := shared.NodeKind._Unsettled_Blank) {
    consume_next_significant_token(parser)

    outer_bound := enter_delimited_region(parser, is_block = false)

    outer_is_ignoring_newlines := parser.is_ignoring_newlines

    parser.is_ignoring_newlines = false

    skip_list_newlines(parser, closer, DELIMITER_CLOSERS)

    has_named := false

    for (get_next_significant_token_kind(parser) not_in DELIMITER_CLOSERS || is_at_ignored_closer(parser)) && !is_at(parser, ._EOF) && !is_at(parser, ._Newline) {
        is_name := is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value)

        if is_name && peek(parser, 1) == ._Equals {
            list_item := start_node(parser)
            name := start_node(parser)

            consume_next_significant_token(parser)

            _ = finish_node(parser, name, ._Name_Referenced)

            consume_next_significant_token(parser)

            if value, _, is_intact := parse_expression(parser); is_intact { settle_blank(parser, value, blank_kind) }
            else { wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY) }

            _ = finish_node(parser, list_item, kind)

            has_named = true
        }
        else if is_expression_start(get_next_significant_token_kind(parser)) {
            if has_named {
                token_index := parser.significant_token_indices[parser.pos]

                record_error(parser, shared.Diagnostic_ArgumentMisplaced { token_index = token_index }, token_index)
            }

            list_item := start_node(parser)

            if value, _, is_intact := parse_expression(parser); is_intact { settle_blank(parser, value, blank_kind) }

            _ = finish_node(parser, list_item, kind)
        }
        else {
            record_expected(parser, categories = { category })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
        }

        skip_list_newlines(parser, closer, DELIMITER_CLOSERS)

        if (get_next_significant_token_kind(parser) in DELIMITER_CLOSERS && !is_at_ignored_closer(parser)) || is_at(parser, ._EOF) || is_at(parser, ._Newline) { break }

        if !is_at(parser, ._Comma) {
            record_expected(parser, tokens = { ._Comma, closer })

            if is_in_unclosed_inline_region(parser) { break }

            wrap_in_error_node_until(parser, LIST_ITEM_RECOVERY)
            skip_list_newlines(parser, closer, DELIMITER_CLOSERS)

            if !is_at(parser, ._Comma) { break }
        }

        consume_next_significant_token(parser)
        skip_list_newlines(parser, closer, DELIMITER_CLOSERS)
    }

    if is_at(parser, closer) { consume_next_significant_token(parser) }

    leave_delimited_region(parser, outer_bound)

    parser.is_ignoring_newlines = outer_is_ignoring_newlines
}
