package zen0__parser

import "../lexer"

Parser :: struct {
    token_list: []lexer.Token,
    significant: []int,        // Indices into `token_list` of the tokens the parser sees
    pos: int,                  // Index into `significant`
    events: [dynamic]Event,
}
