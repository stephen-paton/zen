package zen0__parser

import "../lexer"

// The kind of the significant token `offset` past the next one (so `peek(parser, 0)` is `current(parser)`)
peek :: proc(parser: ^Parser, offset: int) -> (kind: lexer.TokenKind) {
    kind = ._EOF

    if parser.pos + offset < len(parser.significant_indices) { kind = parser.token_list[parser.significant_indices[parser.pos + offset]].kind }

    return
}
