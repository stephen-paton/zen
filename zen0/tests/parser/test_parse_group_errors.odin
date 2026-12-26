package zen0__tests__parser

import "core:testing"

@(test)
test_parse_group_errors :: proc(t: ^testing.T) {
    // a group holds one expression, so a comma is an error (wrapped up to the `)`)
    expect_expression(t, "(x, y)", {
        { depth = 0, kind = ._File, text = "(x, y)" },
        { depth = 1, kind = ._Group, text = "(x, y)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = ", y" },
    }, { { message = "expected `)`, found `,`", at = "," } })

    expect_expression(t, "()", {
        { depth = 0, kind = ._File, text = "()" },
        { depth = 1, kind = ._Group, text = "()" },
    }, { { message = "expected an expression, found `)`", at = ")" } })

    expect_expression(t, "(x", {
        { depth = 0, kind = ._File, text = "(x" },
        { depth = 1, kind = ._Group, text = "(x" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected `)`, found the end of the file", at = "" } })

    // recovery stops at the enclosing `}` when the `)` is missing, so the block still closes
    expect_expression(t, "@block {\n    x :: (a, b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x :: (a, b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x :: (a, b\n    c\n}" },
        { depth = 2, kind = ._Declaration, text = "x :: (a, b\n    c" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Group, text = "(a, b\n    c" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = ", b\n    c" },
    }, { { message = "expected `)`, found `,`", at = "," }, { message = "expected `)`, found `}`", at = "}" } })
}
