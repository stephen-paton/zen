package zen0__tests__lexer

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

// Expect the lexer's diagnostics for `src` to be exactly `expected`, in order (each matched by its message, its number and where in that number it points)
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

        token_index, pos, ok := number_diagnostic_location(diagnostic)

        if !testing.expect(t, ok, "not a number diagnostic", loc = loc) { continue }

        number := token_list[token_index]

        testing.expect_value(t, number.kind, shared.TokenKind._Number, loc)
        testing.expect_value(t, shared.token_text(src, number), expected[i].number, loc)
        testing.expect_value(t, src[pos:number.start + number.length], expected[i].at, loc)
    }
}
