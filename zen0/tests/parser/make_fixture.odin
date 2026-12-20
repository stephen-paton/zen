package zen0__tests__parser

import "../../src/lexer"
import "../../src/parser"

make_fixture :: proc(src: string) -> (fixture: ParserFixture) {
    fixture.token_list = lexer.lex_all(src)
    fixture.significant_indices = parser.significant_token_indices(fixture.token_list[:])
    fixture.parser = { token_list = fixture.token_list[:], significant_indices = fixture.significant_indices[:] }

    return
}
