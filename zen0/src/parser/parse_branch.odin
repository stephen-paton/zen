package zen0__parser

// Parse one arm of an `@if` chain (`@if c @do { ... }`, `@elif c @do { ... }` or `@else @do { ... }`)
//
// On an error, everything up to the next `@do` (or the end of the line) is wrapped in an `_Error` node, so the block still parses
parse_branch :: proc(parser: ^Parser) {
    branch := start(parser)

    has_condition := !at(parser, ._Keyword_Else)

    bump(parser)

    if has_condition {
        if _, ok := parse_expression(parser, in_condition = true); !ok { recover(parser, { ._Keyword_Do, ._Newline, ._Brace_Close }) }
    }

    if !at(parser, ._Keyword_Do) {
        error(parser, "expected `@do`")
        recover(parser, { ._Keyword_Do, ._Newline, ._Brace_Close })
    }

    if at(parser, ._Keyword_Do) { parse_block(parser) }

    _ = complete(parser, branch, ._Branch)
}
