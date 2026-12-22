package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

// Expects `diagnostic`, over the tokens of `src`, to read as exactly `expected`
expect_message :: proc(t: ^testing.T, src: string, diagnostic: shared.Diagnostic, expected: string, loc := #caller_location) {
    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    message := shared.diagnostic_message(diagnostic, src, token_list[:])
    defer delete(message)

    testing.expect_value(t, message, expected, loc)
}
