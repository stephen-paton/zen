package zen0__parser

// Parses a bare loop (`@loop @do { ... }`), with any label before it (`$_name @loop @do { ... }`)
//
// The `@do` must follow the `@loop` on the same line (there is no condition for the body to follow)
//
// A label between the `@loop` and its `@do` is an error (a body takes no label), wrapped so the body still parses
parse_loop :: proc(parser: ^Parser) -> (finished: FinishedMarker) {
    loop := start_node(parser)

    if is_at(parser, ._Comptime_Label) { parse_label_declared(parser) }

    consume_next_significant_token(parser)

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }
    else {
        record_expected(parser, tokens = { ._Keyword_Do })

        if is_at(parser, ._Comptime_Label) && peek(parser, 1) == ._Keyword_Do {
            wrap_in_error_node_until(parser, { ._Keyword_Do })
            parse_block(parser)
        }
    }

    finished = finish_node(parser, loop, ._Loop_Bare)

    return
}
