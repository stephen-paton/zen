package zen0__tests__parser

import "core:testing"

@(test)
test_parse_expression :: proc(t: ^testing.T) {
    // every kind of name
    expect_expression(t, "x", {
        { depth = 0, kind = ._File, text = "x" },
        { depth = 1, kind = ._NameRef, text = "x" },
    })
    expect_expression(t, "Name", {
        { depth = 0, kind = ._File, text = "Name" },
        { depth = 1, kind = ._NameRef, text = "Name" },
    })
    expect_expression(t, "_a", {
        { depth = 0, kind = ._File, text = "_a" },
        { depth = 1, kind = ._NameRef, text = "_a" },
    })
    expect_expression(t, "@", {
        { depth = 0, kind = ._File, text = "@" },
        { depth = 1, kind = ._NameRef, text = "@" },
    })

    // member access
    expect_expression(t, "@.Enum", {
        { depth = 0, kind = ._File, text = "@.Enum" },
        { depth = 1, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 2, kind = ._NameRef, text = "@" },
        { depth = 2, kind = ._NameRef, text = "Enum" },
    })

    // a chain of member accesses nests to the left
    expect_expression(t, "a.b.c", {
        { depth = 0, kind = ._File, text = "a.b.c" },
        { depth = 1, kind = ._MemberAccess, text = "a.b.c" },
        { depth = 2, kind = ._MemberAccess, text = "a.b" },
        { depth = 3, kind = ._NameRef, text = "a" },
        { depth = 3, kind = ._NameRef, text = "b" },
        { depth = 2, kind = ._NameRef, text = "c" },
    })
}
