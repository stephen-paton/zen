package zen0__parser

import "../shared"

// Parses `( item, item, )`, completing each item as a node of `kind`
//
// An item is `value` or `name = value` (the name any single identifier), items are separated by commas (with an
// optional trailing comma), and newlines between items and around commas mean nothing
//
// Every `value` item must come before the first `name = value` one, so a later one is reported (and still parsed)
//
// An item ends with its line, so a line starting with an infix token doesn't continue it (`f(1` then a line `-2)` is an
// error, not `f(1 - 2)`); a group around an item lets it run across lines
parse_paren_items :: proc(parser: ^Parser, kind: shared.NodeKind) {
    // the closers that end the list (its own `)`, or an enclosing `}` or `]` when the `)` is missing)
    end := PAREN_ITEM_RECOVERY - { ._Comma }

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, ._Paren_Close, end)

    has_named := false

    for (current(parser) not_in end || is_at_ignored_closer(parser)) && !at(parser, ._EOF) && !at(parser, ._Newline) {
        is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

        if is_name && peek(parser, 1) == ._Equals {
            item := start(parser)
            name := start(parser)

            bump(parser)

            _ = complete(parser, name, ._Name_Referenced)

            bump(parser)

            if _, _, ok := parse_expression(parser); !ok { recover(parser, PAREN_ITEM_RECOVERY) }

            _ = complete(parser, item, kind)

            has_named = true
        }
        else if is_expression_start(current(parser)) {
            if has_named {
                token_index := parser.significant_indices[parser.pos]

                record_error(parser, shared.Diagnostic_ArgumentMisplaced { token_index = token_index }, token_index)
            }

            item := start(parser)

            parse_expression(parser)

            _ = complete(parser, item, kind)
        }
        else {
            error_expected(parser, categories = { ._Expression })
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
}
