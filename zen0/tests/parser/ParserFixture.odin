package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"

// A parser over `src`, with the storage it borrows
ParserFixture :: struct {
    token_list: [dynamic]lexer.Token,
    significant: [dynamic]i32,
    parser: parser.Parser,
}
