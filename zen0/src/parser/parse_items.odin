package zen0__parser

import "../shared"

// Parses `( item, item, )` or `[ item, item, ]` (whichever `closer` ends), completing each item as a node of `kind`,
// where `recovery` is where recovery stops in an item (its `,`, `closer`, and the closers of any list around it)
//
// An item is `value` or `name = value` (the name any single identifier), items are separated by commas (with an
// optional trailing comma), and newlines between items and around commas mean nothing
//
// Every `value` item must come before the first `name = value` one, so a later one is reported (and still parsed)
//
// A `value` that is a bare `_` is given `blank_kind` (`_Infer` in a type application, where its role is known)
//
// An item ends with its line, so a line starting with an infix token doesn't continue it (`f(1` then a line `-2)` is an
// error, not `f(1 - 2)`); a group around an item lets it run across lines
parse_items :: proc(parser: ^Parser, closer: shared.TokenKind, recovery: bit_set[shared.TokenKind], kind: shared.NodeKind, blank_kind := shared.NodeKind._Unsettled_Blank) {
    // the closers that end the list (its own, or an enclosing one when its own is missing)
    end := recovery - { ._Comma }

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = false

    skip_list_newlines(parser, closer, end)

    has_named := false

    for (current(parser) not_in end || is_at_ignored_closer(parser)) && !at(parser, ._EOF) && !at(parser, ._Newline) {
        is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

        if is_name && peek(parser, 1) == ._Equals {
            item := start(parser)
            name := start(parser)

            bump(parser)

            _ = complete(parser, name, ._Name_Referenced)

            bump(parser)

            if value, _, ok := parse_expression(parser); ok { settle_blank(parser, value, blank_kind) }
            else { recover(parser, recovery) }

            _ = complete(parser, item, kind)

            has_named = true
        }
        else if is_expression_start(current(parser)) {
            if has_named {
                token_index := parser.significant_indices[parser.pos]

                record_error(parser, shared.Diagnostic_ArgumentMisplaced { token_index = token_index }, token_index)
            }

            item := start(parser)

            if value, _, ok := parse_expression(parser); ok { settle_blank(parser, value, blank_kind) }

            _ = complete(parser, item, kind)
        }
        else {
            error_expected(parser, categories = { ._Expression })
            recover(parser, recovery)
        }

        skip_list_newlines(parser, closer, end)

        if (current(parser) in end && !is_at_ignored_closer(parser)) || at(parser, ._EOF) || at(parser, ._Newline) { break }

        if !at(parser, ._Comma) {
            error_expected(parser, tokens = { ._Comma, closer })
            recover(parser, recovery)
            skip_list_newlines(parser, closer, end)

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_list_newlines(parser, closer, end)
    }

    if at(parser, closer) { bump(parser) }
    else { error_expected(parser, tokens = { closer }, is_past_newlines = true) }

    leave_bracket(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind
}
