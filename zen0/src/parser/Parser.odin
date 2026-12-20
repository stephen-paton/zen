package zen0__parser

import "../shared"

Parser :: struct {
    token_list: []shared.Token,
    significant_indices: []i32, // Indices into `token_list` of the tokens the parser sees
    pos: int,                   // Index into `significant_indices`
    events: [dynamic]Event,
}
