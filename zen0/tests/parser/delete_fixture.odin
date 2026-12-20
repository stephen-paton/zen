package zen0__tests__parser

delete_fixture :: proc(fixture: ^ParserFixture) {
    delete(fixture.parser.events)
    delete(fixture.significant_indices)
    delete(fixture.token_list)
}
