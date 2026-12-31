package zen0__parser

// Returns whether the parser is directly inside an inline delimited region without a closer (so a token that can't
// continue it is most likely where its closer was meant to go, and it ends there)
is_in_unclosed_inline_region :: proc(parser: ^Parser) -> (is: bool) {
    _, is = parser.delimited_region.(DelimitedRegion_UnclosedInline)

    return
}
