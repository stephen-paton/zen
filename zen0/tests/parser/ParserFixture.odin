package zen0__tests__parser

import "../../src/parser"
import "../../src/shared"

// A parser over `src`, with the storage it borrows
ParserFixture :: struct {
    token_list: [dynamic]shared.Token, // Every token of `src` (the storage `parser.token_list` borrows)
    significant_indices: [dynamic]i32, // The indices of the significant tokens (the storage `parser.significant_indices` borrows)
    closers: [dynamic]i32,             // The position of the closer matching each opener, and of the opener matching each closer (the storage `parser.closers` borrows)
    implicit_region_ends: [dynamic]i32, // Where indentation ends each unclosed opener's region (the storage `parser.implicit_region_ends` borrows)
    parser: parser.Parser,             // The parser over them
}
