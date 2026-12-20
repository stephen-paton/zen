package zen0__parser

import "../shared"

// Parse a block (`@do { line\n line }`)
//
// Lines are separated by newlines, and blank lines mean nothing
parse_block :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    block := start(parser)

    bump(parser)

    if !at(parser, ._Brace_Open) {
        error(parser, shared.Problem_Expected { tokens = { ._Brace_Open } })

        completed = complete(parser, block, ._Block)

        return
    }

    bump(parser)
    skip_newlines(parser)

    for !at(parser, ._Brace_Close) && !at(parser, ._EOF) {
        parse_line(parser)

        if at(parser, ._Brace_Close) || at(parser, ._EOF) { break }

        if !at(parser, ._Newline) {
            error(parser, shared.Problem_Expected { tokens = { ._Newline } })
            recover(parser, BLOCK_LINE_RECOVERY)
        }

        skip_newlines(parser)
    }

    if at(parser, ._Brace_Close) { bump(parser) }
    else { error(parser, shared.Problem_Expected { tokens = { ._Brace_Close } }) }

    completed = complete(parser, block, ._Block)

    return
}
