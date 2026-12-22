package zen0__parser

import "../shared"

// Returns the kind of the significant token `offset` past the next one (so `peek(parser, 0)` is `current(parser)`)
//
// Inside an interpolation, everything from its end reads as the end of the file
peek :: proc(parser: ^Parser, offset: int) -> (kind: shared.TokenKind) {
    kind = ._EOF

    end := len(parser.significant_indices)

    if end_pos, has_end := parser.end_pos.?; has_end { end = end_pos }
    if parser.pos + offset < end { kind = parser.token_list[parser.significant_indices[parser.pos + offset]].kind }

    return
}
