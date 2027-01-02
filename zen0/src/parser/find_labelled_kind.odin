package zen0__parser

import "../shared"

// Finds the kind of the first token past any newlines from `offset`, which is what a label there names (or `_Newline`
// if a blank line lies among those newlines)
find_labelled_kind :: proc(parser: ^Parser, offset: int) -> (kind: shared.TokenKind) {
    count := offset

    for peek(parser, count) == ._Newline { count += 1 }

    kind = peek(parser, count)

    if count > offset && is_blank_line_ahead(parser, count) { kind = ._Newline }

    return
}
