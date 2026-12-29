package zen0__parser

// Returns whether the delimited region the parser is directly inside has no closer (so a token that can't continue it
// is most likely where its closer was meant to go, and it ends there)
is_in_unclosed_region :: proc(parser: ^Parser) -> (is: bool) {
    is = parser.closer_pos == nil

    return
}
