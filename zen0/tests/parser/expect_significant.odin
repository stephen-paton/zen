package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/parser"
import "../../src/shared"

// Expects the significant tokens of `src` to be exactly `expected`
expect_significant :: proc(t: ^testing.T, src: string, expected: []ExpectedToken, loc := #caller_location) {
    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    indices, closers, implicit_region_ends := parser.significant_token_indices(token_list[:])
    defer delete(indices)
    defer delete(closers)
    defer delete(implicit_region_ends)

    testing.expect_value(t, len(indices), len(expected), loc)

    for i in 0..<min(len(indices), len(expected)) {
        token := token_list[indices[i]]

        testing.expect_value(t, token.kind, expected[i].kind, loc)
        testing.expect_value(t, shared.token_text(src, token), expected[i].text, loc)
    }
}
