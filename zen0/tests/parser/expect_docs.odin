package zen0__tests__parser

import "core:testing"

import "../../src/parser"
import "../../src/shared"

// Expects `src`, parsed as a whole file, to attach exactly the `expected` doc comments, with exactly the
// `expected_diagnostics`
expect_docs :: proc(t: ^testing.T, src: string, expected: []ExpectedDoc, expected_diagnostics: []ExpectedDiagnostic = {}, loc := #caller_location) {
    fixture := make_fixture(src)
    defer delete_fixture(&fixture)

    p := &fixture.parser

    parser.parse_file(p)

    tree := parser.build_tree(p)
    defer shared.delete_tree(&tree)

    parser.attach_docs(&tree, fixture.token_list[:])

    testing.expect_value(t, len(tree.docs), len(expected), loc)

    for i in 0..<min(len(tree.docs), len(expected)) {
        doc := tree.docs[i]
        node := tree.nodes[doc.node_index]

        testing.expect_value(t, shared.slice_token_text(src, fixture.token_list[:], doc.token_index), expected[i].comment, loc)
        testing.expect_value(t, node.kind, expected[i].kind, loc)
        testing.expect_value(t, slice_node_text(src, fixture.token_list[:], node), expected[i].text, loc)
    }

    expect_diagnostics(t, src, fixture.token_list[:], &tree, expected_diagnostics, loc)
}
