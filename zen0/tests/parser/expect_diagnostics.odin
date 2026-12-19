package zen0__tests__parser

import "core:testing"

import "../../src/parser"

// Expect the tree's diagnostic messages to be exactly `expected`, in order
expect_diagnostics :: proc(t: ^testing.T, tree: ^parser.Tree, expected: []string, loc := #caller_location) {
    testing.expect_value(t, len(tree.diagnostics), len(expected), loc)

    for i in 0..<min(len(tree.diagnostics), len(expected)) { testing.expect_value(t, tree.diagnostics[i].message, expected[i], loc) }
}
