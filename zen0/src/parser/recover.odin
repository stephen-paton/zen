package zen0__parser

import "../shared"

// Wraps everything up to the next token in `stop` in an `_Error` node
//
// Nested parentheses, braces and brackets are skipped whole, so a token in `stop` inside them does not end the skip
//
// The closer of the bracket around it always ends the skip, so recovery never consumes a closer whose opener is still
// open (and anything further out lies past the bracket's bound)
//
// Newlines just before a token in `stop` (or the end of the file) are left out, so they stay with what follows
recover :: proc(parser: ^Parser, stop: bit_set[shared.TokenKind]) {
    m := start(parser)

    consumed := false
    depth := 0

    for !at(parser, ._EOF) {
        if depth == 0 && (current(parser) in stop || is_at_closer(parser)) { break }

        if depth == 0 && at(parser, ._Newline) {
            offset := 0

            for peek(parser, offset) == ._Newline { offset += 1 }

            if peek(parser, offset) in stop || peek(parser, offset) == ._EOF { break }
        }

        #partial switch current(parser) {
            case ._Paren_Open, ._Brace_Open, ._Bracket_Open:
                depth += 1
            case ._Paren_Close, ._Brace_Close, ._Bracket_Close:
                if depth > 0 { depth -= 1 }
        }

        bump(parser)

        consumed = true
    }

    if consumed { _ = complete(parser, m, ._Error) }
    else { abandon(parser, m) }
}
