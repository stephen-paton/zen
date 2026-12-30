package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"
import "../../src/shared"

// Returns a parser over `src`, with the storage it borrows (freed by `delete_fixture`)
make_fixture :: proc(src: string) -> (fixture: ParserFixture) {
    lexer_diagnostics: [dynamic]shared.Diagnostic
    fixture.token_list, lexer_diagnostics = lexer.lex_all(src)
    delete(lexer_diagnostics)
    fixture.significant_token_indices, fixture.matched_delimiter_indices, fixture.implicit_region_ends = parser.find_significant_tokens_and_match_delimiters(fixture.token_list[:])
    fixture.parser = { token_list = fixture.token_list[:], significant_token_indices = fixture.significant_token_indices[:], matched_delimiter_indices = fixture.matched_delimiter_indices[:], implicit_region_ends = fixture.implicit_region_ends[:] }

    return
}
