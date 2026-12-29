package zen0__parser

// Bounds the parser for the contents of the delimited region whose opener was just consumed, returning the bound to
// restore once it is left (see `leave_delimited`)
//
// A delimited region with a closer is read up to and including it (and recovery never consumes it, see `is_at_closer`),
// and one without ends just before the closer of the delimited region around it, so nothing inside an unclosed region
// can consume a closer that belongs further out (or sooner, where indentation ends it, see `significant_token_indices`)
enter_delimited :: proc(parser: ^Parser) -> (outer: Bound) {
    outer = { end_pos = parser.end_pos, closer_pos = parser.closer_pos }

    end := len(parser.significant_indices)

    if outer_end, has_end := outer.end_pos.?; has_end { end = outer_end }

    bound_end := end

    if closer := int(parser.closers[parser.pos - 1]); closer >= 0 {
        bound_end = min(end, closer + 1)
        parser.closer_pos = closer
    }
    else {
        if around, has_around := parser.closer_pos.?; has_around { bound_end = min(end, around) }

        if implicit_region_end := int(parser.implicit_region_ends[parser.pos - 1]); implicit_region_end >= 0 { bound_end = min(bound_end, implicit_region_end) }

        parser.closer_pos = nil
    }

    if bound_end < end { parser.end_pos = bound_end }

    return
}
