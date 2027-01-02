package zen0__parser

// Parses one arm of an `@if` chain, of a `@while` and its tail, or of a `@for`'s tail (`@if c @do { ... }`,
// `@while c @do { ... }`, `@elif c @do { ... }` or `@else @do { ... }`)
//
// Newlines between a condition and its `@do` mean nothing (a condition is always followed by its body), unless a blank
// line lies among them
//
// On an error, everything up to the next `@do` (or the end of the line) is wrapped in an `_Error` node, so the body
// still parses
parse_if_branch :: proc(parser: ^Parser) {
    branch := start_node(parser)

    has_condition := !is_at(parser, ._Keyword_Else)

    consume_next_significant_token(parser)

    if has_condition {
        if _, _, is_intact := parse_expression(parser); !is_intact { wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY) }

        skip_newlines_before(parser, { ._Keyword_Do })
    }

    if !is_at(parser, ._Keyword_Do) {
        record_expected(parser, tokens = { ._Keyword_Do })
        wrap_in_error_node_until(parser, BEFORE_BODY_RECOVERY)
    }

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }

    _ = finish_node(parser, branch, ._Branch_If)
}
