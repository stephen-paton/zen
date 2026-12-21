package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"
import "../../src/shared"

make_fixture :: proc(src: string) -> (fixture: ParserFixture) {
    lexer_diagnostics: [dynamic]shared.Diagnostic
    fixture.token_list, lexer_diagnostics = lexer.lex_all(src)
    delete(lexer_diagnostics)
    fixture.significant_indices = parser.significant_token_indices(fixture.token_list[:])
    fixture.parser = { token_list = fixture.token_list[:], significant_indices = fixture.significant_indices[:] }

    return
}
