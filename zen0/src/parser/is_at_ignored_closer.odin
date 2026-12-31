package zen0__parser

// Returns whether the significant token `offset` past the next one (as `peek` counts) is a closer that ends nothing
//
// Inside a matched delimited region only its own closer ends anything, and a closer of any other kind there is a stray
// (a closer of its own kind before it would have matched an opener inside it, which is parsed or skipped whole)
//
// Outside every delimited region, and inside a block or a body without a closer, a closer ends nothing (such a block
// ends where indentation ends it)
//
// Inside an inline delimited region without a closer, any closer ends it (most likely its own, mistyped)
is_at_ignored_closer :: proc(parser: ^Parser, offset := 0) -> (is: bool) {
    kind := peek(parser, offset)

    if kind not_in DELIMITER_CLOSERS { return }

    switch region in parser.delimited_region {
    case nil: is = true
    case DelimitedRegion_Closed: is = kind != parser.token_list[parser.significant_token_indices[region.closer_pos]].kind
    case DelimitedRegion_UnclosedBlock: is = true
    case DelimitedRegion_UnclosedInline: is = false
    }

    return
}
