package zen0__tests__parser

import "core:testing"

import "../../src/shared"

@(test)
test_parse_call_errors :: proc(t: ^testing.T) {
    expect_expression(t, "f(x", {
        { depth = 0, kind = ._File, text = "f(x" },
        { depth = 1, kind = ._Call, text = "f(x" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    }, { shared.Problem_Expected { tokens = { ._Paren_Close } } })

    // a missing comma reports once, and the next argument still parses
    expect_expression(t, "f(x y, z)", {
        { depth = 0, kind = ._File, text = "f(x y, z)" },
        { depth = 1, kind = ._Call, text = "f(x y, z)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "y" },
        { depth = 2, kind = ._Argument, text = "z" },
        { depth = 3, kind = ._Name_Referenced, text = "z" },
    }, { shared.Problem_Expected { tokens = { ._Comma, ._Paren_Close } } })

    // a missing comma across a newline is still a missing comma
    expect_expression(t, "f(x\ny)", {
        { depth = 0, kind = ._File, text = "f(x\ny)" },
        { depth = 1, kind = ._Call, text = "f(x\ny)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "y" },
    }, { shared.Problem_Expected { tokens = { ._Comma, ._Paren_Close } } })

    // an empty argument reports once
    expect_expression(t, "f(, x)", {
        { depth = 0, kind = ._File, text = "f(, x)" },
        { depth = 1, kind = ._Call, text = "f(, x)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    }, { shared.Problem_Expected { categories = { ._Expression } } })

    expect_expression(t, "f(n = )", {
        { depth = 0, kind = ._File, text = "f(n = )" },
        { depth = 1, kind = ._Call, text = "f(n = )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "n =" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
    }, { shared.Problem_Expected { categories = { ._Expression } } })

    // recovery stops at the enclosing `}` when the `)` is missing, so the block still closes
    expect_expression(t, "@do {\n    g(a b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    g(a b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    g(a b\n    c\n}" },
        { depth = 2, kind = ._Call, text = "g(a b\n    c\n" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Error, text = "b\n    c\n" },
    }, { shared.Problem_Expected { tokens = { ._Comma, ._Paren_Close } }, shared.Problem_Expected { tokens = { ._Paren_Close } } })

    // recovery skips nested parentheses whole, so their newlines do not stop it
    expect_file(t, "_a :: f(\n    b,\n)\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: f(\n    b,\n)\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: f(\n    b,\n)" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { shared.Problem_Expected { categories = { ._Declaration } } })
}
