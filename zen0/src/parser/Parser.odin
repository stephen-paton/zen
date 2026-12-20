package zen0__parser

import "../lexer"

Parser :: struct {
    token_list: []lexer.Token,
    significant_indices: []i32, // Indices into `token_list` of the tokens the parser sees
    pos: int,                   // Index into `significant_indices`
    events: [dynamic]Event,
}
