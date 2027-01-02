package zen0__parser

import "../shared"

// Consumes the next significant token into the current node
consume_next_significant_token :: proc(parser: ^Parser) {
    assert(!is_at(parser, ._EOF), "consuming the end of the file")

    skip_ignored_newlines(parser)

    // an opener without a closer is reported as it is consumed, however it is consumed (inside its own region, or
    // skipped by recovery), and even where the opener has another diagnostic (which can't explain it, since the
    // pre-pass found it before any of them)
    if get_next_significant_token_kind(parser) in DELIMITER_OPENERS && parser.matched_delimiter_indices[parser.pos] == SIGNIFICANT_TOKEN_INDEX_NONE {
        token_index := parser.significant_token_indices[parser.pos]

        append(&parser.diagnostics, shared.Diagnostic_DelimiterUnclosed { token_index = token_index })
    }

    // a closer without an opener is reported as it is consumed, if nothing reported it where it was found
    if is_stray_closer(parser, parser.pos) {
        token_index := parser.significant_token_indices[parser.pos]

        record_error(parser, shared.Diagnostic_DelimiterUnopened { token_index = token_index }, token_index)
    }

    append(&parser.events, Event_Token {})

    parser.pos += 1

    parser.peek_count = 0
}
