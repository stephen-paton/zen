package zen0__tests__parser

// Frees everything `fixture` owns
delete_fixture :: proc(fixture: ^ParserFixture) {
    delete(fixture.parser.events)
    delete(fixture.parser.unfinished_marker_event_indices)
    delete(fixture.parser.diagnostics)
    delete(fixture.implicit_region_ends)
    delete(fixture.matched_delimiter_indices)
    delete(fixture.significant_token_indices)
    delete(fixture.lexer_diagnostics)
    delete(fixture.token_list)
}
