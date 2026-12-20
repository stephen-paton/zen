package zen0__parser

import "../shared"

// Parse `( item, item, )`, completing each item as a node of `kind`
//
// An item is `value` or `name = value` (the name any single identifier), items are separated by commas (with an optional trailing comma),
// and newlines between items and around commas mean nothing
parse_paren_items :: proc(parser: ^Parser, kind: shared.NodeKind) {
    // the closers that end the list (its own `)`, or an enclosing `}` or `]` when the `)` is missing)
    end := PAREN_ITEM_RECOVERY - { ._Comma }

    bump(parser)
    skip_newlines(parser)

    for (current(parser) not_in end) && !at(parser, ._EOF) {
        is_name := at(parser, ._Identifier_Type) || at(parser, ._Identifier_Value)

        if is_name && peek(parser, 1) == ._Equals {
            item := start(parser)
            name := start(parser)

            bump(parser)

            _ = complete(parser, name, ._Name_Referenced)

            bump(parser)

            if _, _, ok := parse_expression(parser); !ok { recover(parser, PAREN_ITEM_RECOVERY) }

            _ = complete(parser, item, kind)
        } else if is_expression_start(current(parser)) {
            item := start(parser)

            parse_expression(parser)

            _ = complete(parser, item, kind)
        } else {
            error(parser, shared.Problem_Expected { categories = { ._Expression } })
            recover(parser, PAREN_ITEM_RECOVERY)
        }

        skip_newlines(parser)

        if current(parser) in end || at(parser, ._EOF) { break }

        if !at(parser, ._Comma) {
            error(parser, shared.Problem_Expected { tokens = { ._Comma, ._Paren_Close } })
            recover(parser, PAREN_ITEM_RECOVERY)

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_newlines(parser)
    }

    if at(parser, ._Paren_Close) { bump(parser) }
    else { error(parser, shared.Problem_Expected { tokens = { ._Paren_Close } }) }
}
