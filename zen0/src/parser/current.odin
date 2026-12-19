package zen0__parser

import "../lexer"

// The kind of the next significant token
current :: proc(parser: ^Parser) -> (kind: lexer.TokenKind) {
    kind = ._EOF

    if parser.pos < len(parser.significant) { kind = parser.token_list[parser.significant[parser.pos]].kind }

    return
}
