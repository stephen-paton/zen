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

    significant_token_indices, matched_delimiter_indices, implicit_region_ends := parser.find_significant_tokens_and_match_delimiters(token_list[:])
    defer delete(significant_token_indices)
    defer delete(matched_delimiter_indices)
    defer delete(implicit_region_ends)

    testing.expect_value(t, len(significant_token_indices), len(expected), loc)

    for i in 0..<min(len(significant_token_indices), len(expected)) {
        token := token_list[significant_token_indices[i]]

        testing.expect_value(t, token.kind, expected[i].kind, loc)
        testing.expect_value(t, shared.slice_token_text(src, token_list[:], significant_token_indices[i]), expected[i].text, loc)
    }
}
