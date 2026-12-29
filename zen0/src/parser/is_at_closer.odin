package zen0__parser

// Returns whether the next significant token (past any newlines, where they mean nothing) is the closer of the
// innermost bracket around the parser (never, when that bracket has no closer)
is_at_closer :: proc(parser: ^Parser) -> (is: bool) {
    closer, has_closer := parser.closer_pos.?

    if !has_closer { return }

    pos := parser.pos

    for parser.is_newline_blind && pos < closer && parser.token_list[parser.significant_indices[pos]].kind == ._Newline { pos += 1 }

    is = pos == closer

    return
}
