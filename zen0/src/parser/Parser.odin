package zen0__parser

import "../shared"

Parser :: struct {
    token_list: []shared.Token,
    significant_indices: []i32, // Indices into `token_list` of the tokens the parser sees
    pos: int,                   // Index into `significant_indices`
    end_pos: Maybe(int),        // Where the interpolation being parsed ends (from there, the parser sees the end of the file)
    events: [dynamic]Event,
}
