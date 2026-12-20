package zen0__tests__parser

import "core:testing"

import "../../src/parser"

// Expect `src`, parsed as a whole file, to produce exactly the `expected` tree and diagnostics
expect_file :: proc(t: ^testing.T, src: string, expected: []ExpectedNode, expected_diagnostics: []parser.Problem = {}, loc := #caller_location) {
    fixture := make_fixture(src)
    defer delete_fixture(&fixture)

    p := &fixture.parser

    parser.parse_file(p)

    tree := parser.build_tree(p)
    defer parser.delete_tree(&tree)

    expect_tree_valid(t, fixture.token_list[:], &tree, loc)
    expect_tree(t, src, fixture.token_list[:], &tree, expected, loc)
    expect_diagnostics(t, &tree, expected_diagnostics, loc)
}
