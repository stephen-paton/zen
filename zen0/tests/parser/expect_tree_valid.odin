package zen0__tests__parser

import "core:testing"

import "../../src/parser"
import "../../src/shared"

// Expects the tree to be well formed
//
// Well formed means the root covers every token (so the tree is lossless), every child lies within its parent, siblings
// are in order without overlapping, no node but the root begins or ends with a newline or a token the parser never sees
// (trivia, or a misplaced `@raw`), and no token has more than one diagnostic (besides the report of an opener with no
// closer, which can come with one other)
expect_tree_valid :: proc(t: ^testing.T, token_list: []shared.Token, tree: ^shared.Tree, loc := #caller_location) {
    if !testing.expect(t, len(tree.nodes) > 0, "tree has no root", loc = loc) { return }

    root := tree.nodes[0]

    testing.expect_value(t, root.token_start, 0, loc)
    testing.expect_value(t, root.token_end, shared.TokenIndex(len(token_list)), loc)
    testing.expect_value(t, root.subtree_end, shared.NodeIndex(len(tree.nodes)), loc)

    for node, i in tree.nodes {
        testing.expect(t, node.token_start <= node.token_end, "node range is reversed", loc = loc)
        testing.expect(t, node.subtree_end > shared.NodeIndex(i) && node.subtree_end <= shared.NodeIndex(len(tree.nodes)), "node subtree out of bounds", loc = loc)

        previous_end := node.token_start
        child := shared.NodeIndex(i + 1)

        for child < node.subtree_end {
            c := tree.nodes[child]

            testing.expect(t, c.token_start >= previous_end, "child starts before its previous sibling ends", loc = loc)
            testing.expect(t, c.token_end <= node.token_end, "child ends after its parent", loc = loc)
            testing.expect(t, c.subtree_end <= node.subtree_end, "child subtree escapes its parent", loc = loc)

            previous_end = c.token_end
            child = c.subtree_end
        }

        if i == 0 || node.token_start == node.token_end { continue }

        testing.expect(t, is_allowed_at_node_edge(token_list, node.token_start), "node begins with a newline or trivia", loc = loc)
        testing.expect(t, is_allowed_at_node_edge(token_list, node.token_end - 1), "node ends with a newline or trivia", loc = loc)
    }

    for diagnostic, i in tree.diagnostics {
        for other in tree.diagnostics[i + 1:] {
            _, is_unclosed := diagnostic.(shared.Diagnostic_DelimiterUnclosed)
            _, is_other_unclosed := other.(shared.Diagnostic_DelimiterUnclosed)

            is_allowed := is_unclosed != is_other_unclosed

            testing.expect(t, is_allowed || shared.get_diagnostic_token_index(diagnostic) != shared.get_diagnostic_token_index(other), "a token has more than one diagnostic", loc = loc)
        }
    }
}

// Returns whether the token at `token_index` may sit at a node's edge (so not a newline, trivia, or a misplaced `@raw`)
@(private="file")
is_allowed_at_node_edge :: proc(token_list: []shared.Token, token_index: shared.TokenIndex) -> (is: bool) {
    kind := token_list[token_index].kind

    is = kind != ._Newline && !parser.is_trivia(kind) && (kind != ._Keyword_Raw || parser.is_raw_before_string(token_list, token_index))

    return
}
