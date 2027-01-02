package zen0__tests__parser

import "core:testing"

import "../../src/parser"
import "../../src/shared"

@(test)
test_build_tree :: proc(t: ^testing.T) {
    // the root owns everything, including leading and trailing trivia
    {
        src := "  a |- c\n"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)

        parser.consume_next_significant_token(p)
        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
        })
    }

    // an empty file
    {
        src := ""

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = "" },
        })
    }

    // a child starts at its first significant token and ends after its last (surrounding trivia goes to the parent)
    {
        src := " a  b "

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)
        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, m, ._Declaration)
        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Declaration, text = "a  b" },
        })
    }

    // a continuation inside a node stays inside it
    {
        src := "a\n+"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)
        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, m, ._Declaration)
        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Declaration, text = src },
        })
    }

    // `start_parent_node` starts the parent before the child it was attached to
    {
        src := "@.Enum { _a }"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)

        access := parser.start_node(p)

        parser.consume_next_significant_token(p) // @
        parser.consume_next_significant_token(p) // .
        parser.consume_next_significant_token(p) // Enum

        access_done := parser.finish_node(p, access, ._MemberAccess)
        construction := parser.start_parent_node(p, access_done)

        literal := parser.start_node(p)

        parser.consume_next_significant_token(p) // {
        parser.consume_next_significant_token(p) // _a
        parser.consume_next_significant_token(p) // }

        _ = parser.finish_node(p, literal, ._Literal_Brace)
        _ = parser.finish_node(p, construction, ._Construction)
        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Construction, text = src },
            { depth = 2, kind = ._MemberAccess, text = "@.Enum" },
            { depth = 2, kind = ._Literal_Brace, text = "{ _a }" },
        })
    }

    // a chain of `start_parent_node`s starts each parent outermost first
    {
        src := "a b c"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)

        first := parser.finish_node(p, m, ._Declaration)
        middle := parser.start_parent_node(p, first)

        parser.consume_next_significant_token(p)

        second := parser.finish_node(p, middle, ._MemberAccess)
        outer := parser.start_parent_node(p, second)

        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, outer, ._Construction)
        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Construction, text = "a b c" },
            { depth = 2, kind = ._MemberAccess, text = "a b" },
            { depth = 3, kind = ._Declaration, text = "a" },
        })
    }

    // an abandoned node leaves its tokens in the parent
    {
        src := "a"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)
        parser.abandon_node(p, m)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
        })
    }

    // an abandoned node started by `start_parent_node` leaves the finished node in the parent
    {
        src := "a"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)

        done := parser.finish_node(p, m, ._Declaration)
        outer := parser.start_parent_node(p, done)

        parser.abandon_node(p, outer)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Declaration, text = "a" },
        })
    }

    // even when a token comes after it (so it is left as a tombstone)
    {
        src := "a b"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)
        m := parser.start_node(p)

        parser.consume_next_significant_token(p)

        done := parser.finish_node(p, m, ._Declaration)
        outer := parser.start_parent_node(p, done)

        parser.consume_next_significant_token(p)
        parser.abandon_node(p, outer)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Declaration, text = "a" },
        })
    }

    // an empty node sits at the next significant token, covering nothing
    {
        src := "a b"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)

        parser.consume_next_significant_token(p)
        m := parser.start_node(p)

        _ = parser.finish_node(p, m, ._Error)

        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Error, text = "" },
        })
        testing.expect_value(t, tree.nodes[1].token_start, 2) // `b`
    }

    // a diagnostic records the significant token the parser was at
    {
        src := "a b"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start_node(p)

        parser.consume_next_significant_token(p)
        parser.record_expected(p, tokens = { ._Colon })
        parser.consume_next_significant_token(p)

        _ = parser.finish_node(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        if testing.expect_value(t, len(tree.diagnostics), 1) {
            testing.expect_value(t, tree.diagnostics[0], shared.Diagnostic_Expected { tokens = { ._Colon }, token_index = 2 }) // `b`
        }
    }
}
