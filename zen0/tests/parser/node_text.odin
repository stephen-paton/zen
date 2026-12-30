package zen0__tests__parser

import "../../src/shared"

// Returns the source text a node covers, trivia included
node_text :: proc(src: string, token_list: []shared.Token, node: shared.Node) -> (text: string) {
    if node.token_start == node.token_end { return }

    start := token_list[node.token_start].start
    end := node.token_end < shared.TokenIndex(len(token_list)) ? token_list[node.token_end].start : token_list[node.token_end - 1].start

    text = src[start:end]

    return
}
