package zen0__parser

import "../shared"

// Consumes any newlines inside a list whose closer is `closer` (where `end` holds every token that ends it), unless
// what follows them ends something outside the list (another closer that ends anything, or the end of the file), so a
// list left unclosed leaves them to the line around it
skip_list_newlines :: proc(parser: ^Parser, closer: shared.TokenKind, end: bit_set[shared.TokenKind]) {
    offset := 0

    for peek(parser, offset) == ._Newline { offset += 1 }

    next := peek(parser, offset)

    if next == ._EOF || (next in end && next != closer && !is_at_ignored_closer(parser, offset)) { return }

    skip_newlines(parser)
}
