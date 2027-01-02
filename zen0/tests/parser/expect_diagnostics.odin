package zen0__tests__parser

import "core:testing"

import "../../src/shared"

// Expects the tree's diagnostics to be exactly `expected`, in order (each matched by its message and the text of the
// token it points at)
expect_diagnostics :: proc(t: ^testing.T, src: string, token_list: []shared.Token, tree: ^shared.Tree, expected: []ExpectedDiagnostic, loc := #caller_location) {
    testing.expect_value(t, len(tree.diagnostics), len(expected), loc)

    for i in 0..<min(len(tree.diagnostics), len(expected)) {
        diagnostic := tree.diagnostics[i]

        message := shared.format_diagnostic_message(diagnostic, src, token_list)
        defer delete(message)

        testing.expect_value(t, message, expected[i].message, loc)
        testing.expect_value(t, shared.slice_token_text(src, token_list, shared.get_diagnostic_token_index(diagnostic)), expected[i].at, loc)
    }
}
