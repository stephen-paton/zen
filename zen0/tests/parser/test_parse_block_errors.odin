package zen0__tests__parser

import "core:testing"

import "../../src/shared"

@(test)
test_parse_block_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@do", {
        { depth = 0, kind = ._File, text = "@do" },
        { depth = 1, kind = ._Block, text = "@do" },
    }, { shared.Problem_Expected { tokens = { ._Brace_Open } } })

    expect_expression(t, "@do { a", {
        { depth = 0, kind = ._File, text = "@do { a" },
        { depth = 1, kind = ._Block, text = "@do { a" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { shared.Problem_Expected { tokens = { ._Brace_Close } } })

    // one line per line, and the next line still parses
    expect_expression(t, "@do {\n    a b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    a b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    a b\n    c\n}" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    }, { shared.Problem_Expected { tokens = { ._Newline } } })

    // recovery stops at the block's `}`
    expect_expression(t, "@do { a b }", {
        { depth = 0, kind = ._File, text = "@do { a b }" },
        { depth = 1, kind = ._Block, text = "@do { a b }" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { shared.Problem_Expected { tokens = { ._Newline } } })

    expect_expression(t, "@do { : a\n    b }", {
        { depth = 0, kind = ._File, text = "@do { : a\n    b }" },
        { depth = 1, kind = ._Block, text = "@do { : a\n    b }" },
        { depth = 2, kind = ._Error, text = ": a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { shared.Problem_Expected { categories = { ._Expression } } })

    // a declaration's recovery also stops at the block's `}`
    expect_expression(t, "@do { x : }", {
        { depth = 0, kind = ._File, text = "@do { x : }" },
        { depth = 1, kind = ._Block, text = "@do { x : }" },
        { depth = 2, kind = ._Declaration, text = "x :" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
    }, { shared.Problem_Expected { tokens = { ._Colon, ._Equals }, categories = { ._Type } } })

    expect_expression(t, "@do { a = }", {
        { depth = 0, kind = ._File, text = "@do { a = }" },
        { depth = 1, kind = ._Block, text = "@do { a = }" },
        { depth = 2, kind = ._Assignment, text = "a =" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { shared.Problem_Expected { categories = { ._Expression } } })

    // assignment is a whole line, so it does not chain
    expect_expression(t, "@do { a = b = c }", {
        { depth = 0, kind = ._File, text = "@do { a = b = c }" },
        { depth = 1, kind = ._Block, text = "@do { a = b = c }" },
        { depth = 2, kind = ._Assignment, text = "a = b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Error, text = "= c" },
    }, { shared.Problem_Expected { tokens = { ._Newline } } })

    expect_expression(t, "@do { @mut : a }", {
        { depth = 0, kind = ._File, text = "@do { @mut : a }" },
        { depth = 1, kind = ._Block, text = "@do { @mut : a }" },
        { depth = 2, kind = ._Declaration, text = "@mut : a" },
        { depth = 3, kind = ._Error, text = ": a" },
    }, { shared.Problem_Expected { categories = { ._Name } } })
}
