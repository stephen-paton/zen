package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"

// The source text a node covers, trivia included
node_text :: proc(src: string, token_list: []lexer.Token, node: parser.Node) -> (text: string) {
    if node.token_start == node.token_end { return }

    first := token_list[node.token_start]
    last := token_list[node.token_end - 1]

    text = src[first.start:(last.start + last.length)]

    return
}
