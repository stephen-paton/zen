package zen0__tests__parser

import "core:testing"

@(test)
test_parse_expression_construction :: proc(t: ^testing.T) {
    expect_expression(t, "U8 x", {
        { depth = 0, kind = ._File, text = "U8 x" },
        { depth = 1, kind = ._Construction, text = "U8 x" },
        { depth = 2, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "MyEnum _a", {
        { depth = 0, kind = ._File, text = "MyEnum _a" },
        { depth = 1, kind = ._Construction, text = "MyEnum _a" },
        { depth = 2, kind = ._Name_Referenced, text = "MyEnum" },
        { depth = 2, kind = ._Name_Referenced, text = "_a" },
    })

    // a member access ending in a type is type-shaped
    expect_expression(t, "@.Enum _a", {
        { depth = 0, kind = ._File, text = "@.Enum _a" },
        { depth = 1, kind = ._Construction, text = "@.Enum _a" },
        { depth = 2, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Enum" },
        { depth = 2, kind = ._Name_Referenced, text = "_a" },
    })

    // the value is a whole expression, so constructions nest to the right
    expect_expression(t, "Outer Inner x", {
        { depth = 0, kind = ._File, text = "Outer Inner x" },
        { depth = 1, kind = ._Construction, text = "Outer Inner x" },
        { depth = 2, kind = ._Name_Referenced, text = "Outer" },
        { depth = 2, kind = ._Construction, text = "Inner x" },
        { depth = 3, kind = ._Name_Referenced, text = "Inner" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // a construction may itself be a type, so the result keeps constructing
    expect_expression(t, "A b c", {
        { depth = 0, kind = ._File, text = "A b c" },
        { depth = 1, kind = ._Construction, text = "A b c" },
        { depth = 2, kind = ._Construction, text = "A b" },
        { depth = 3, kind = ._Name_Referenced, text = "A" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    // a lowercase name is not type-shaped, so `y` is not consumed
    expect_expression(t, "x y", {
        { depth = 0, kind = ._File, text = "x y" },
        { depth = 1, kind = ._Name_Referenced, text = "x" },
    })

    // a member access ending in a value is not type-shaped either
    expect_expression(t, "@.Enum.x y", {
        { depth = 0, kind = ._File, text = "@.Enum.x y" },
        { depth = 1, kind = ._MemberAccess, text = "@.Enum.x" },
        { depth = 2, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Enum" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // a newline ends the expression
    expect_expression(t, "U8\nx", {
        { depth = 0, kind = ._File, text = "U8\nx" },
        { depth = 1, kind = ._Name_Referenced, text = "U8" },
    })

    // but inside brackets it does not
    expect_expression(t, "(U8\n    x)", {
        { depth = 0, kind = ._File, text = "(U8\n    x)" },
        { depth = 1, kind = ._Group, text = "(U8\n    x)" },
        { depth = 2, kind = ._Construction, text = "U8\n    x" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })
}
