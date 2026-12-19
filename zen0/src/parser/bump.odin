package zen0__parser

// Consume the next significant token into the current node
bump :: proc(parser: ^Parser) {
    assert(!at(parser, ._EOF), "bump at EOF")

    append(&parser.events, EventToken {})

    parser.pos += 1
}
