package zen0__parser

// Parses a bare loop (`@loop @do { ... }`), with any label before it (`$_name @loop @do { ... }`)
//
// The `@do` must follow the `@loop` on the same line (there is no condition for the body to follow)
//
// A label between the `@loop` and its `@do` is an error (a body takes no label), wrapped so the body still parses
parse_loop :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    loop := start(parser)

    if is_at(parser, ._Comptime_Label) { parse_label_declared(parser) }

    bump(parser)

    if is_at(parser, ._Keyword_Do) { parse_block(parser) }
    else {
        record_expected(parser, tokens = { ._Keyword_Do })

        if is_at(parser, ._Comptime_Label) && peek(parser, 1) == ._Keyword_Do {
            recover(parser, { ._Keyword_Do })
            parse_block(parser)
        }
    }

    completed = complete(parser, loop, ._Loop_Bare)

    return
}
