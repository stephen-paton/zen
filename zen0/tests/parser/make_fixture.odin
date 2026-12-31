package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"

// Returns a parser over `src`, with the storage it borrows and the lexer's diagnostics (freed by `delete_fixture`)
make_fixture :: proc(src: string) -> (fixture: ParserFixture) {
    fixture.token_list, fixture.lexer_diagnostics = lexer.lex_all(src)
    fixture.significant_token_indices, fixture.matched_delimiter_indices, fixture.implicit_region_ends = parser.find_significant_tokens_and_match_delimiters(fixture.token_list[:])
    fixture.parser = { token_list = fixture.token_list[:], significant_token_indices = fixture.significant_token_indices[:], matched_delimiter_indices = fixture.matched_delimiter_indices[:], implicit_region_ends = fixture.implicit_region_ends[:] }

    return
}
