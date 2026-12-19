package zen0__parser

import "../lexer"

Parser :: struct {
    token_list: []lexer.Token,
    significant: []int,        // indices into `token_list` of the tokens the parser sees
    pos: int,                  // index into `significant`
    events: [dynamic]Event,
}
