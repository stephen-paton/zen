package zen0__tests__parser

import "core:testing"

import "../../src/parser"
import "../../src/shared"

// Expects `src`, parsed as one expression inside a file, to produce exactly the `expected` tree and diagnostics
expect_expression :: proc(t: ^testing.T, src: string, expected: []ExpectedNode, expected_diagnostics: []ExpectedDiagnostic = {}, loc := #caller_location) {
    fixture := make_fixture(src)
    defer delete_fixture(&fixture)

    p := &fixture.parser

    root := parser.start_node(p)

    parser.parse_expression(p)

    _ = parser.finish_node(p, root, ._File)

    tree := parser.build_tree(p)
    defer shared.delete_tree(&tree)

    expect_tree_valid(t, fixture.token_list[:], &tree, loc)
    expect_tree(t, src, fixture.token_list[:], &tree, expected, loc)
    expect_diagnostics(t, src, fixture.token_list[:], &tree, expected_diagnostics, loc)
}
