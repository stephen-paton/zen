package zen0__tests__parser

import "../../src/parser"
import "../../src/shared"

// A parser over `src`, with the storage it borrows and the lexer's diagnostics
ParserFixture :: struct {
    token_list: [dynamic]shared.Token,                                // Every token of `src` (the storage `parser.token_list` borrows)
    lexer_diagnostics: [dynamic]shared.Diagnostic,                    // The diagnostics reported by the lexer, in the order found
    significant_token_indices: [dynamic]shared.TokenIndex,            // The indices of the significant tokens (the storage `parser.significant_token_indices` borrows)
    matched_delimiter_indices: [dynamic]shared.SignificantTokenIndex, // The position of the closer matching each opener, and of the opener matching each closer (the storage `parser.matched_delimiter_indices` borrows)
    implicit_region_ends: [dynamic]shared.SignificantTokenIndex,      // Where indentation ends each unclosed opener's region (the storage `parser.implicit_region_ends` borrows)
    parser: parser.Parser,                                            // The parser over them
}
