package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/parser"

// Expect a diagnostic of `problem`, at the first token of `src`, to read as exactly `expected`
expect_message :: proc(t: ^testing.T, src: string, problem: parser.Problem, expected: string, loc := #caller_location) {
    token_list := lexer.lex_all(src)
    defer delete(token_list)

    message := parser.diagnostic_message({ problem = problem, token_index = 0 }, src, token_list[:])
    defer delete(message)

    testing.expect_value(t, message, expected, loc)
}
