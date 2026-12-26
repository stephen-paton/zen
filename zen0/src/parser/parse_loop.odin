package zen0__parser

// Parses a bare loop (`@loop @do { ... }`), with any label before it (`$_name @loop @do { ... }`)
//
// The `@do` must follow the `@loop` on the same line (there is no condition for the body to follow)
parse_loop :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    loop := start(parser)

    if at(parser, ._Comptime_Label) { parse_label_declared(parser) }

    bump(parser)

    if at(parser, ._Keyword_Do) { parse_block(parser) }
    else { error_expected(parser, tokens = { ._Keyword_Do }) }

    completed = complete(parser, loop, ._Loop_Bare)

    return
}
