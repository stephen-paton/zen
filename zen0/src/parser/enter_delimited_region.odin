package zen0__parser

import "../shared"

// Bounds the parser for the contents of the delimited region whose opener was just consumed, returning the bound to
// restore once it is left (see `leave_delimited_region`)
//
// A delimited region with a closer is read up to and including it (and recovery never consumes it, see
// `wrap_in_error_node_until`), and one without ends just before the closer of the delimited region around it, so
// nothing inside an unclosed region can consume a closer that belongs further out (or sooner, where indentation ends
// it, see `find_significant_tokens_and_match_delimiters`)
//
// One without a closer is recorded as a block or a body when `is_block` is set, and as inline otherwise (see
// `is_at_ignored_closer` for which closers end each)
enter_delimited_region :: proc(parser: ^Parser, is_block: bool) -> (outer: Bound) {
    outer = { end_pos = parser.end_pos, delimited_region = parser.delimited_region }

    end := shared.SignificantTokenIndex(len(parser.significant_token_indices))

    if outer_end, has_end := outer.end_pos.?; has_end { end = outer_end }

    bound_end := end

    if closer := parser.matched_delimiter_indices[parser.pos - 1]; closer != SIGNIFICANT_TOKEN_INDEX_NONE {
        bound_end = min(end, closer + 1)
        parser.delimited_region = DelimitedRegion_Closed { closer_pos = closer }
    }
    else {
        if around, has_around := parser.delimited_region.(DelimitedRegion_Closed); has_around { bound_end = min(end, around.closer_pos) }

        if implicit_region_end := parser.implicit_region_ends[parser.pos - 1]; implicit_region_end != SIGNIFICANT_TOKEN_INDEX_NONE { bound_end = min(bound_end, implicit_region_end) }

        if is_block { parser.delimited_region = DelimitedRegion_UnclosedBlock {} } else { parser.delimited_region = DelimitedRegion_UnclosedInline {} }
    }

    if bound_end < end { parser.end_pos = bound_end }

    return
}
