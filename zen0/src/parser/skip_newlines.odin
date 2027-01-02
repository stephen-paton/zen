package zen0__parser

// Consumes any newlines into the current node (for places where a newline means nothing)
skip_newlines :: proc(parser: ^Parser) {
    for is_at(parser, ._Newline) { consume_next_significant_token(parser) }
}
