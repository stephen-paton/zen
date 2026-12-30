package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

// Expects `src` to lex to the `expected` token list, with no diagnostics
expect_tokens :: proc(t: ^testing.T, src: string, expected: []ExpectedToken, loc := #caller_location) {
    token_list, diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(diagnostics)

    testing.expect_value(t, len(diagnostics), 0, loc)

    testing.expect_value(t, len(token_list), len(expected), loc)

    for i in 0..<min(len(token_list), len(expected)) {
        testing.expect_value(t, token_list[i].kind, expected[i].kind, loc)
        testing.expect_value(t, shared.slice_token_text(src, token_list[:], shared.TokenIndex(i)), expected[i].text, loc)
    }
}
