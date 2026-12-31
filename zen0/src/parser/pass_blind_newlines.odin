package zen0__parser

import "../shared"

// Consumes any newlines at the parser's position into the current node, where newlines mean nothing (inside a group)
//
// It is called just before something is consumed or opened (not after), and it never passes the parser's bound (where
// what is being parsed ends)
pass_blind_newlines :: proc(parser: ^Parser) {
    if !parser.is_newline_blind { return }

    end := shared.SignificantTokenIndex(len(parser.significant_token_indices))

    if end_pos, has_end := parser.end_pos.?; has_end { end = end_pos }

    for parser.pos < end && parser.token_list[parser.significant_token_indices[parser.pos]].kind == ._Newline {
        append(&parser.events, Event_Token {})

        parser.pos += 1

        parser.peek_count = 0
    }
}
