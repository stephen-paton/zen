package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/parser"

// Expect the tree, in preorder, to be exactly `expected`
expect_tree :: proc(t: ^testing.T, src: string, token_list: []lexer.Token, tree: ^parser.Tree, expected: []ExpectedNode, loc := #caller_location) {
    depths := make([]int, len(tree.nodes))
    defer delete(depths)

    for node, i in tree.nodes {
        child := i + 1

        for child < int(node.subtree_end) {
            depths[child] = depths[i] + 1
            child = int(tree.nodes[child].subtree_end)
        }
    }

    testing.expect_value(t, len(tree.nodes), len(expected), loc)

    for i in 0..<min(len(tree.nodes), len(expected)) {
        testing.expect_value(t, depths[i], expected[i].depth, loc)
        testing.expect_value(t, tree.nodes[i].kind, expected[i].kind, loc)
        testing.expect_value(t, node_text(src, token_list, tree.nodes[i]), expected[i].text, loc)
    }
}
