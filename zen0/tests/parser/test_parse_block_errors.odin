package zen0__tests__parser

import "core:testing"

@(test)
test_parse_block_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@do", {
        { depth = 0, kind = ._File, text = "@do" },
        { depth = 1, kind = ._Block, text = "@do" },
    }, { "expected `{`" })

    expect_expression(t, "@do { a", {
        { depth = 0, kind = ._File, text = "@do { a" },
        { depth = 1, kind = ._Block, text = "@do { a" },
        { depth = 2, kind = ._Name, text = "a" },
    }, { "expected `}`" })

    // one line per line, and the next line still parses
    expect_expression(t, "@do {\n    a b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    a b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    a b\n    c\n}" },
        { depth = 2, kind = ._Name, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
        { depth = 2, kind = ._Name, text = "c" },
    }, { "expected a newline" })

    // recovery stops at the block's `}`
    expect_expression(t, "@do { a b }", {
        { depth = 0, kind = ._File, text = "@do { a b }" },
        { depth = 1, kind = ._Block, text = "@do { a b }" },
        { depth = 2, kind = ._Name, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { "expected a newline" })

    expect_expression(t, "@do { : a\n    b }", {
        { depth = 0, kind = ._File, text = "@do { : a\n    b }" },
        { depth = 1, kind = ._Block, text = "@do { : a\n    b }" },
        { depth = 2, kind = ._Error, text = ": a" },
        { depth = 2, kind = ._Name, text = "b" },
    }, { "expected an expression" })

    // a declaration's recovery also stops at the block's `}`
    expect_expression(t, "@do { x : }", {
        { depth = 0, kind = ._File, text = "@do { x : }" },
        { depth = 1, kind = ._Block, text = "@do { x : }" },
        { depth = 2, kind = ._Declaration, text = "x :" },
        { depth = 3, kind = ._Name, text = "x" },
    }, { "expected a type, `:` or `=`" })

    expect_expression(t, "@do { a = }", {
        { depth = 0, kind = ._File, text = "@do { a = }" },
        { depth = 1, kind = ._Block, text = "@do { a = }" },
        { depth = 2, kind = ._Assignment, text = "a =" },
        { depth = 3, kind = ._Name, text = "a" },
    }, { "expected an expression" })

    // assignment is a whole line, so it does not chain
    expect_expression(t, "@do { a = b = c }", {
        { depth = 0, kind = ._File, text = "@do { a = b = c }" },
        { depth = 1, kind = ._Block, text = "@do { a = b = c }" },
        { depth = 2, kind = ._Assignment, text = "a = b" },
        { depth = 3, kind = ._Name, text = "a" },
        { depth = 3, kind = ._Name, text = "b" },
        { depth = 2, kind = ._Error, text = "= c" },
    }, { "expected a newline" })

    expect_expression(t, "@do { @mut : a }", {
        { depth = 0, kind = ._File, text = "@do { @mut : a }" },
        { depth = 1, kind = ._Block, text = "@do { @mut : a }" },
        { depth = 2, kind = ._Declaration, text = "@mut : a" },
        { depth = 3, kind = ._Error, text = ": a" },
    }, { "expected a name" })
}
