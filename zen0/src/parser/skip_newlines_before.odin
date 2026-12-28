package zen0__parser

import "../shared"

// Consumes any newlines into the current node if a token in `kinds` follows them (for a part that always follows what
// comes before it, so it may begin the next line), unless a blank line lies among them
skip_newlines_before :: proc(parser: ^Parser, kinds: bit_set[shared.TokenKind]) {
    offset := 0

    for peek(parser, offset) == ._Newline { offset += 1 }

    if peek(parser, offset) in kinds && !is_blank_line_ahead(parser, offset) { skip_newlines(parser) }
}
