package zen0__parser

import "../shared"

// Parse a brace literal (`{ item, item, }`)
//
// Items are separated by commas (with an optional trailing comma), and newlines between items and around commas mean nothing
parse_brace_literal :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    // the closers that end the literal (its own `}`, or an enclosing `)` or `]` when the `}` is missing)
    end := BRACE_ITEM_RECOVERY - { ._Comma }
    literal := start(parser)

    bump(parser)
    skip_newlines(parser)

    for (current(parser) not_in end) && !at(parser, ._EOF) {
        if is_expression_start(current(parser)) {
            item := start(parser)

            parse_expression(parser)

            _ = complete(parser, item, ._Unsettled_BraceItem)
        } else {
            error(parser, shared.Problem_Expected { categories = { ._Item } })
            recover(parser, BRACE_ITEM_RECOVERY)
        }

        skip_newlines(parser)

        if current(parser) in end || at(parser, ._EOF) { break }

        if !at(parser, ._Comma) {
            error(parser, shared.Problem_Expected { tokens = { ._Comma, ._Brace_Close } })
            recover(parser, BRACE_ITEM_RECOVERY)

            if !at(parser, ._Comma) { break }
        }

        bump(parser)
        skip_newlines(parser)
    }

    if at(parser, ._Brace_Close) { bump(parser) }
    else { error(parser, shared.Problem_Expected { tokens = { ._Brace_Close } }) }

    completed = complete(parser, literal, ._BraceLiteral)

    return
}
