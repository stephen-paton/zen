package zen0__parser

// Consumes any newlines at the parser's position into the current node, where newlines mean nothing (inside a group)
//
// It is called just before something is consumed or opened (not after), so a newline after a node's last token never
// lands inside that node
pass_blind_newlines :: proc(parser: ^Parser) {
    if !parser.is_newline_blind { return }

    for parser.pos < len(parser.significant_indices) && parser.token_list[parser.significant_indices[parser.pos]].kind == ._Newline {
        append(&parser.events, Event_Token {})

        parser.pos += 1
    }
}
