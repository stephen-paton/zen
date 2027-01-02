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

        message := shared.format_diagnostic_message(diagnostic, src, token_list[:])
        defer delete(message)

        testing.expect_value(t, message, expected[i].message, loc)

        token_index := shared.get_diagnostic_token_index(diagnostic)
        pos := shared.get_diagnostic_pos(diagnostic, token_list[:])
        testing.expect_value(t, shared.slice_token_text(src, token_list[:], token_index), expected[i].token, loc)
        testing.expect_value(t, src[pos:token_list[token_index + 1].start], expected[i].at, loc)
    }
}
