package zen0__tests__parser

import "../../src/parser"
import "../../src/shared"

// A parser over `src`, with the storage it borrows
ParserFixture :: struct {
    token_list: [dynamic]shared.Token,
    significant_indices: [dynamic]i32,
    parser: parser.Parser,
}
