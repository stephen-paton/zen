package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/parser"

// Expect the tree to be well formed
//
// (the root covers every token, so the tree is lossless, every child lies within its parent, and siblings are in order without overlapping)
expect_tree_valid :: proc(t: ^testing.T, token_list: []lexer.Token, tree: ^parser.Tree, loc := #caller_location) {
    if !testing.expect(t, len(tree.nodes) > 0, "tree has no root", loc = loc) { return }

    root := tree.nodes[0]

    testing.expect_value(t, root.token_start, 0, loc)
    testing.expect_value(t, root.token_end, i32(len(token_list)), loc)
    testing.expect_value(t, root.subtree_end, i32(len(tree.nodes)), loc)

    for node, i in tree.nodes {
        testing.expect(t, node.token_start <= node.token_end, "node range is reversed", loc = loc)
        testing.expect(t, int(node.subtree_end) > i && int(node.subtree_end) <= len(tree.nodes), "node subtree out of bounds", loc = loc)

        previous_end := node.token_start
        child := i + 1

        for child < int(node.subtree_end) {
            c := tree.nodes[child]

            testing.expect(t, c.token_start >= previous_end, "child starts before its previous sibling ends", loc = loc)
            testing.expect(t, c.token_end <= node.token_end, "child ends after its parent", loc = loc)
            testing.expect(t, c.subtree_end <= node.subtree_end, "child subtree escapes its parent", loc = loc)

            previous_end = c.token_end
            child = int(c.subtree_end)
        }
    }
}
