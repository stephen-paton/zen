package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_parse_group_errors :: proc(t: ^testing.T) {
    // a group holds one expression, so a comma is an error (wrapped up to the `)`)
    expect_expression(t, "(x, y)", {
        { depth = 0, kind = ._File, text = "(x, y)" },
        { depth = 1, kind = ._Group, text = "(x, y)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = ", y" },
    }, { parser.Problem_Expected { tokens = { ._Paren_Close } } })

    expect_expression(t, "()", {
        { depth = 0, kind = ._File, text = "()" },
        { depth = 1, kind = ._Group, text = "()" },
    }, { parser.Problem_Expected { categories = { ._Expression } } })

    expect_expression(t, "(x", {
        { depth = 0, kind = ._File, text = "(x" },
        { depth = 1, kind = ._Group, text = "(x" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    }, { parser.Problem_Expected { tokens = { ._Paren_Close } } })

    // recovery stops at the enclosing `}` when the `)` is missing, so the block still closes
    expect_expression(t, "@do {\n    x :: (a, b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    x :: (a, b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    x :: (a, b\n    c\n}" },
        { depth = 2, kind = ._Declaration, text = "x :: (a, b\n    c\n" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Group, text = "(a, b\n    c\n" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = ", b\n    c\n" },
    }, { parser.Problem_Expected { tokens = { ._Paren_Close } }, parser.Problem_Expected { tokens = { ._Paren_Close } } })
}
