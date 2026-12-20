package zen0__tests__parser

import "core:testing"

@(test)
test_parse_group :: proc(t: ^testing.T) {
    expect_expression(t, "(x)", {
        { depth = 0, kind = ._File, text = "(x)" },
        { depth = 1, kind = ._Group, text = "(x)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // newlines around the expression mean nothing
    expect_expression(t, "(\n    x\n)", {
        { depth = 0, kind = ._File, text = "(\n    x\n)" },
        { depth = 1, kind = ._Group, text = "(\n    x\n)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // a group takes the shape of the expression inside it, so a group around a type constructs
    expect_expression(t, "(A) x", {
        { depth = 0, kind = ._File, text = "(A) x" },
        { depth = 1, kind = ._Construction, text = "(A) x" },
        { depth = 2, kind = ._Group, text = "(A)" },
        { depth = 3, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // a group after a type is the value of a construction
    expect_expression(t, "A (x)", {
        { depth = 0, kind = ._File, text = "A (x)" },
        { depth = 1, kind = ._Construction, text = "A (x)" },
        { depth = 2, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._Group, text = "(x)" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // the value is the whole chain to its right, so redundant parentheses change nothing
    expect_expression(t, "A (x).y", {
        { depth = 0, kind = ._File, text = "A (x).y" },
        { depth = 1, kind = ._Construction, text = "A (x).y" },
        { depth = 2, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._MemberAccess, text = "(x).y" },
        { depth = 3, kind = ._Group, text = "(x)" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    expect_expression(t, "A (x)(y)", {
        { depth = 0, kind = ._File, text = "A (x)(y)" },
        { depth = 1, kind = ._Construction, text = "A (x)(y)" },
        { depth = 2, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._Call, text = "(x)(y)" },
        { depth = 3, kind = ._Group, text = "(x)" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Argument, text = "y" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    // a member of the constructed value needs the construction wrapped
    expect_expression(t, "(A x).y", {
        { depth = 0, kind = ._File, text = "(A x).y" },
        { depth = 1, kind = ._MemberAccess, text = "(A x).y" },
        { depth = 2, kind = ._Group, text = "(A x)" },
        { depth = 3, kind = ._Construction, text = "A x" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // the condition rule does not reach inside a group
    expect_expression(t, "@if (A @do { b }) @do { c }", {
        { depth = 0, kind = ._File, text = "@if (A @do { b }) @do { c }" },
        { depth = 1, kind = ._If, text = "@if (A @do { b }) @do { c }" },
        { depth = 2, kind = ._IfBranch, text = "@if (A @do { b }) @do { c }" },
        { depth = 3, kind = ._Group, text = "(A @do { b })" },
        { depth = 4, kind = ._Construction, text = "A @do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "A" },
        { depth = 5, kind = ._Block, text = "@do { b }" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Block, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })
}
