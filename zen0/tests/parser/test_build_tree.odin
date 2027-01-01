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

        root := parser.start(p)

        parser.bump(p)
        parser.bump(p)

        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)
        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)
        parser.bump(p)

        _ = parser.complete(p, m, ._Declaration)
        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)
        parser.bump(p)

        _ = parser.complete(p, m, ._Declaration)
        _ = parser.complete(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
            { depth = 1, kind = ._Declaration, text = src },
        })
    }

    // `precede` opens the parent before the child it was attached to
    {
        src := "@.Enum { _a }"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start(p)

        access := parser.start(p)

        parser.bump(p) // @
        parser.bump(p) // .
        parser.bump(p) // Enum

        access_done := parser.complete(p, access, ._MemberAccess)
        construction := parser.precede(p, access_done)

        literal := parser.start(p)

        parser.bump(p) // {
        parser.bump(p) // _a
        parser.bump(p) // }

        _ = parser.complete(p, literal, ._Literal_Brace)
        _ = parser.complete(p, construction, ._Construction)
        _ = parser.complete(p, root, ._File)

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

    // a chain of `precede`s opens each parent outermost first
    {
        src := "a b c"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)

        first := parser.complete(p, m, ._Declaration)
        middle := parser.precede(p, first)

        parser.bump(p)

        second := parser.complete(p, middle, ._MemberAccess)
        outer := parser.precede(p, second)

        parser.bump(p)

        _ = parser.complete(p, outer, ._Construction)
        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)
        parser.abandon(p, m)

        _ = parser.complete(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)
        expect_tree(t, src, fixture.token_list[:], &tree, {
            { depth = 0, kind = ._File, text = src },
        })
    }

    // an abandoned node opened by `precede` leaves the completed node in the parent
    {
        src := "a"

        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)

        done := parser.complete(p, m, ._Declaration)
        outer := parser.precede(p, done)

        parser.abandon(p, outer)

        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)
        m := parser.start(p)

        parser.bump(p)

        done := parser.complete(p, m, ._Declaration)
        outer := parser.precede(p, done)

        parser.bump(p)
        parser.abandon(p, outer)

        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)

        parser.bump(p)
        m := parser.start(p)

        _ = parser.complete(p, m, ._Error)

        parser.bump(p)

        _ = parser.complete(p, root, ._File)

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

        root := parser.start(p)

        parser.bump(p)
        parser.record_expected(p, tokens = { ._Colon })
        parser.bump(p)

        _ = parser.complete(p, root, ._File)

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        if testing.expect_value(t, len(tree.diagnostics), 1) {
            testing.expect_value(t, tree.diagnostics[0], shared.Diagnostic_Expected { tokens = { ._Colon }, token_index = 2 }) // `b`
        }
    }
}
