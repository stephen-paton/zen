package zen0__parser

// Returns whether the next significant token (past any newlines, where they mean nothing) is the closer of the
// innermost delimited region around the parser (never, when that region has no closer)
is_at_closer :: proc(parser: ^Parser) -> (is: bool) {
    region, has_closer := parser.delimited_region.(DelimitedRegion_Closed)

    if !has_closer { return }

    closer := region.closer_pos

    pos := parser.pos

    for parser.is_newline_blind && pos < closer && parser.token_list[parser.significant_token_indices[pos]].kind == ._Newline { pos += 1 }

    is = pos == closer

    return
}
