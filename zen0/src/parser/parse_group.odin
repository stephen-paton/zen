package zen0__parser

import "../shared"

// Parse a group (`(expression)`), which takes the shape of the expression inside it
//
// The condition rule does not reach inside, and newlines around the expression mean nothing
//
// A group holds one expression, so anything else before its `)` is an error (wrapped up to the `)`)
parse_group :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape) {
    group := start(parser)

    bump(parser)
    skip_newlines(parser)

    shape = ._Value

    if _, inner_shape, ok := parse_expression(parser); ok { shape = inner_shape }
    else { recover(parser, GROUP_RECOVERY) }

    skip_newlines(parser)

    if !at(parser, ._Paren_Close) && !at(parser, ._EOF) {
        error(parser, shared.Problem_Expected { tokens = { ._Paren_Close } })
        recover(parser, GROUP_RECOVERY)
    }

    if at(parser, ._Paren_Close) { bump(parser) }
    else { error(parser, shared.Problem_Expected { tokens = { ._Paren_Close } }) }

    completed = complete(parser, group, ._Group)

    return
}
