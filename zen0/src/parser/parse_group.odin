package zen0__parser

// Parses a group (`(expression)`), which takes the shape of the expression inside it
//
// The condition rule does not reach inside, and newlines anywhere inside it mean nothing (so its expression can run
// across lines however it likes)
//
// A group holds one expression, so anything else before its `)` is an error (wrapped up to the `)`)
parse_group :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape) {
    group := start(parser)

    bump(parser)

    outer_bound := enter_bracket(parser)

    outer_is_newline_blind := parser.is_newline_blind

    parser.is_newline_blind = true

    shape = ._Value

    if _, inner_shape, ok := parse_expression(parser); ok { shape = inner_shape }
    else { recover(parser, GROUP_RECOVERY) }

    if !at(parser, ._Paren_Close) && !at(parser, ._EOF) {
        error_expected(parser, tokens = { ._Paren_Close })
        recover(parser, GROUP_RECOVERY)
    }

    if at(parser, ._Paren_Close) { bump(parser) }
    else { error_expected(parser, tokens = { ._Paren_Close }) }

    leave_bracket(parser, outer_bound)

    parser.is_newline_blind = outer_is_newline_blind

    completed = complete(parser, group, ._Group)

    return
}
