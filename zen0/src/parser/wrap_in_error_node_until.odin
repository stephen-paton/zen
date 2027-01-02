package zen0__parser

import "../shared"

// Wraps everything until the next token in `stop` in an `_Error` node
//
// Nested parentheses, braces, brackets and interpolations with a closer are skipped whole (through the closer that
// matches them), so a token in `stop` inside them does not end the skip; one without a closer is skipped by itself,
// since what it holds ends where the delimited region around it ends
//
// A closer that ends the delimited region around it always ends the skip (its own, or any closer inside an inline one
// without a closer), so recovery never consumes a closer whose opener is still open (anything further out lies past
// the region's bound)
//
// A closer that ends nothing is skipped like any other token (see `is_at_ignored_closer`)
//
// Newlines just before a token in `stop`, a closer that ends the skip, or the end of the file are left out, so they
// stay with what follows
wrap_in_error_node_until :: proc(parser: ^Parser, stop: bit_set[shared.TokenKind]) {
    m := start_node(parser)

    consumed := false

    for !is_at(parser, ._EOF) {
        if (get_next_significant_token_kind(parser) in (stop + DELIMITER_CLOSERS) && !is_at_ignored_closer(parser)) || is_at_closer(parser) { break }

        if is_at(parser, ._Newline) {
            offset := 0

            for peek(parser, offset) == ._Newline { offset += 1 }

            if (peek(parser, offset) in (stop + DELIMITER_CLOSERS) && !is_at_ignored_closer(parser, offset)) || peek(parser, offset) == ._EOF { break }
        }

        is_opener := get_next_significant_token_kind(parser) in DELIMITER_OPENERS || is_at(parser, ._Interpolation_Opener)

        consume_next_significant_token(parser)

        consumed = true

        // an opener with a closer is skipped whole, through its closer
        if closer := parser.matched_delimiter_indices[parser.pos - 1]; is_opener && closer != SIGNIFICANT_TOKEN_INDEX_NONE {
            for parser.pos <= closer && !is_at(parser, ._EOF) { consume_next_significant_token(parser) }
        }
    }

    if consumed { _ = finish_node(parser, m, ._Error) }
    else { abandon_node(parser, m) }
}

// Returns whether the next significant token (past any newlines, where they mean nothing) is the closer of the
// innermost delimited region around the parser (never, when that region has no closer)
@(private="file")
is_at_closer :: proc(parser: ^Parser) -> (is: bool) {
    region, has_closer := parser.delimited_region.(DelimitedRegion_Closed)

    if !has_closer { return }

    closer := region.closer_pos

    pos := parser.pos

    for parser.is_ignoring_newlines && pos < closer && parser.token_list[parser.significant_token_indices[pos]].kind == ._Newline { pos += 1 }

    is = pos == closer

    return
}
