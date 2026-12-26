package zen0__parser

// Parses one arm of an `@if` chain (`@if c @do { ... }`, `@elif c @do { ... }` or `@else @do { ... }`, each block with
// any label)
//
// Newlines between a condition and its block mean nothing (a condition is always followed by its block), unless a
// blank line lies among them
//
// On an error, everything up to the next `@do` or label (or the end of the line) is wrapped in an `_Error` node, so the
// block still parses
parse_if_branch :: proc(parser: ^Parser) {
    branch := start(parser)

    has_condition := !at(parser, ._Keyword_Else)

    bump(parser)

    if has_condition {
        if _, _, ok := parse_expression(parser, in_condition = true); !ok { recover(parser, IF_BRANCH_RECOVERY) }

        offset := 0

        for peek(parser, offset) == ._Newline { offset += 1 }

        next := peek(parser, offset)

        if (next == ._Keyword_Do || next == ._Comptime_Label) && !is_blank_line_ahead(parser, offset) { skip_newlines(parser) }
    }

    if !at(parser, ._Keyword_Do) && !at(parser, ._Comptime_Label) {
        error_expected(parser, tokens = { ._Keyword_Do, ._Comptime_Label })
        recover(parser, IF_BRANCH_RECOVERY)
    }

    if at(parser, ._Keyword_Do) || at(parser, ._Comptime_Label) { parse_block(parser) }

    _ = complete(parser, branch, ._IfBranch)
}
