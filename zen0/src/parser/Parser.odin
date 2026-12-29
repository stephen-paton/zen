package zen0__parser

import "../shared"

// The state of parsing one file's tokens into events
Parser :: struct {
    token_list: []shared.Token, // Every token of the file, trivia included
    significant_indices: []i32, // Indices into `token_list` of the tokens the parser sees
    closers: []i32,             // For each position, the position of the closer matching the opener there, or of the opener matching the closer there (or -1)
    implicit_region_ends: []i32, // For each position, where the delimited region of the opener there ends, if indentation ends it (or -1)
    pos: int,                   // Index into `significant_indices`
    end_pos: Maybe(int),        // Where what is being parsed ends (an interpolation, or a delimited region's contents), from which the parser sees the end of the file
    closer_pos: Maybe(int),     // The position of the closer of the innermost delimited region around the parser, if it has one (so no other closer ends anything in it)
    is_newline_blind: bool,     // Whether newlines mean nothing where the parser is (inside a group), so it looks past them
    events: [dynamic]Event,     // What the parser has recorded so far (turned into the tree by `build_tree`)
    error_token_indices: [dynamic]i32, // The tokens that already have a diagnostic (so none gets a second)
}
