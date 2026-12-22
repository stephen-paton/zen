package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

// Expects the lexer's diagnostics for `src` to be exactly `expected`, in order (each matched by its message, its token
// and where in that token it points)
expect_diagnostics :: proc(t: ^testing.T, src: string, expected: []ExpectedDiagnostic, loc := #caller_location) {
    token_list, diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(diagnostics)

    testing.expect_value(t, len(diagnostics), len(expected), loc)

    for i in 0..<min(len(diagnostics), len(expected)) {
        diagnostic := diagnostics[i]

        message := shared.diagnostic_message(diagnostic, src, token_list[:])
        defer delete(message)

        testing.expect_value(t, message, expected[i].message, loc)

        token_index, pos := diagnostic_location(diagnostic, token_list[:])
        token := token_list[token_index]

        testing.expect_value(t, shared.token_text(src, token), expected[i].token, loc)
        testing.expect_value(t, src[pos:token.start + token.length], expected[i].at, loc)
    }
}
