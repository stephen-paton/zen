package zen0__tests__parser

import "core:testing"

import "../../src/shared"

// Expect the problems of the tree's diagnostics to be exactly `expected`, in order
expect_diagnostics :: proc(t: ^testing.T, tree: ^shared.Tree, expected: []shared.Problem, loc := #caller_location) {
    testing.expect_value(t, len(tree.diagnostics), len(expected), loc)

    for i in 0..<min(len(tree.diagnostics), len(expected)) { testing.expect_value(t, tree.diagnostics[i].problem, expected[i], loc) }
}
