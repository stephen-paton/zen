package zen0__parser

import "../shared"

// The state of parsing one file's tokens into events
Parser :: struct {
    token_list: []shared.Token, // Every token of the file, trivia included
    significant_indices: []i32, // Indices into `token_list` of the tokens the parser sees
    pos: int,                   // Index into `significant_indices`
    end_pos: Maybe(int),        // Where the interpolation being parsed ends (from there, the parser sees the end of the file)
    is_newline_blind: bool,     // Whether newlines mean nothing where the parser is (inside a group), so it looks past them
    events: [dynamic]Event,     // What the parser has recorded so far (turned into the tree by `build_tree`)
}
