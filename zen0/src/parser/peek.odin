package zen0__parser

import "../shared"

// Returns the kind of the significant token `offset` past the next one (so `peek(parser, 0)` is
// `get_next_significant_token_kind(parser)`)
//
// Where newlines mean nothing (inside a group), they are looked past, as though they weren't there
//
// Inside an interpolation, everything from its end reads as the end of the file
peek :: proc(parser: ^Parser, offset: int) -> (kind: shared.TokenKind) {
    kind = ._EOF

    parser.peek_count += 1

    ensure(parser.peek_count <= PEEK_COUNT_MAX, "the parser seems stuck")

    end := shared.SignificantTokenIndex(len(parser.significant_token_indices))

    if end_pos, has_end := parser.end_pos.?; has_end { end = end_pos }

    // the tokens still to pass before the one wanted
    remaining := offset

    for pos := parser.pos; pos < end; pos += 1 {
        pos_kind := parser.token_list[parser.significant_token_indices[pos]].kind

        if parser.is_ignoring_newlines && pos_kind == ._Newline { continue }

        if remaining == 0 {
            kind = pos_kind

            return
        }

        remaining -= 1
    }

    return
}
