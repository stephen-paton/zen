package zen0__parser

// Parses one arm of an `@if` chain or a `@while` and its tail (`@if c @do { ... }`, `@while c @do { ... }`,
// `@elif c @do { ... }` or `@else @do { ... }`)
//
// Newlines between a condition and its `@do` mean nothing (a condition is always followed by its block), unless a blank
// line lies among them
//
// On an error, everything up to the next `@do` (or the end of the line) is wrapped in an `_Error` node, so the block
// still parses
parse_if_branch :: proc(parser: ^Parser) {
    branch := start(parser)

    has_condition := !at(parser, ._Keyword_Else)

    bump(parser)

    if has_condition {
        if _, _, ok := parse_expression(parser, in_condition = true); !ok { recover(parser, IF_BRANCH_RECOVERY) }

        offset := 0

        for peek(parser, offset) == ._Newline { offset += 1 }

        if peek(parser, offset) == ._Keyword_Do && !is_blank_line_ahead(parser, offset) { skip_newlines(parser) }
    }

    if !at(parser, ._Keyword_Do) {
        error_expected(parser, tokens = { ._Keyword_Do })
        recover(parser, IF_BRANCH_RECOVERY)
    }

    if at(parser, ._Keyword_Do) { parse_block(parser) }

    _ = complete(parser, branch, ._IfBranch)
}
