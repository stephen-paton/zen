package zen0__parser

// Consumes the next significant token into the current node
bump :: proc(parser: ^Parser) {
    assert(!at(parser, ._EOF), "bump at EOF")

    pass_blind_newlines(parser)

    append(&parser.events, Event_Token {})

    parser.pos += 1
}
