package zen0__tests__parser

import "core:testing"

@(test)
test_parse_call :: proc(t: ^testing.T) {
    expect_expression(t, "f()", {
        { depth = 0, kind = ._File, text = "f()" },
        { depth = 1, kind = ._Call, text = "f()" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
    })

    expect_expression(t, "f(x)", {
        { depth = 0, kind = ._File, text = "f(x)" },
        { depth = 1, kind = ._Call, text = "f(x)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // the trailing comma is optional
    expect_expression(t, "f(x, y, )", {
        { depth = 0, kind = ._File, text = "f(x, y, )" },
        { depth = 1, kind = ._Call, text = "f(x, y, )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Argument, text = "y" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    // an argument may be named by any single identifier
    expect_expression(t, "f(n = x, Type = y)", {
        { depth = 0, kind = ._File, text = "f(n = x, Type = y)" },
        { depth = 1, kind = ._Call, text = "f(n = x, Type = y)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "n = x" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Argument, text = "Type = y" },
        { depth = 3, kind = ._Name_Referenced, text = "Type" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    // newlines between arguments and around commas mean nothing
    expect_expression(t, "f(\n    x,\n    y\n)", {
        { depth = 0, kind = ._File, text = "f(\n    x,\n    y\n)" },
        { depth = 1, kind = ._Call, text = "f(\n    x,\n    y\n)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Argument, text = "y" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    // calls and member accesses chain to the left
    expect_expression(t, "a.b(c).d(e)", {
        { depth = 0, kind = ._File, text = "a.b(c).d(e)" },
        { depth = 1, kind = ._Call, text = "a.b(c).d(e)" },
        { depth = 2, kind = ._MemberAccess, text = "a.b(c).d" },
        { depth = 3, kind = ._Call, text = "a.b(c)" },
        { depth = 4, kind = ._MemberAccess, text = "a.b" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 4, kind = ._Argument, text = "c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "d" },
        { depth = 2, kind = ._Argument, text = "e" },
        { depth = 3, kind = ._Name_Referenced, text = "e" },
    })

    // a call may return a type, so it can be constructed from
    expect_expression(t, "f(x) y", {
        { depth = 0, kind = ._File, text = "f(x) y" },
        { depth = 1, kind = ._Construction, text = "f(x) y" },
        { depth = 2, kind = ._Call, text = "f(x)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    expect_expression(t, "f(x) { _a }", {
        { depth = 0, kind = ._File, text = "f(x) { _a }" },
        { depth = 1, kind = ._Construction, text = "f(x) { _a }" },
        { depth = 2, kind = ._Call, text = "f(x)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Literal_Brace, text = "{ _a }" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 4, kind = ._Name_Referenced, text = "_a" },
    })

    // a member access ending in a type is a type, even after a call
    expect_expression(t, "f(x).Y z", {
        { depth = 0, kind = ._File, text = "f(x).Y z" },
        { depth = 1, kind = ._Construction, text = "f(x).Y z" },
        { depth = 2, kind = ._MemberAccess, text = "f(x).Y" },
        { depth = 3, kind = ._Call, text = "f(x)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "Y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    })

    // in a condition, an argument can be constructed from a block
    expect_expression(t, "@if f(A @block { b }) @do { c }", {
        { depth = 0, kind = ._File, text = "@if f(A @block { b }) @do { c }" },
        { depth = 1, kind = ._If, text = "@if f(A @block { b }) @do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@if f(A @block { b }) @do { c }" },
        { depth = 3, kind = ._Call, text = "f(A @block { b })" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "A @block { b }" },
        { depth = 5, kind = ._Construction, text = "A @block { b }" },
        { depth = 6, kind = ._Name_Referenced, text = "A" },
        { depth = 6, kind = ._Block, text = "@block { b }" },
        { depth = 7, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })
}
