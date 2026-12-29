package zen0__tests__parser

import "core:testing"

@(test)
test_parse_call_errors :: proc(t: ^testing.T) {
    expect_expression(t, "f(x", {
        { depth = 0, kind = ._File, text = "f(x" },
        { depth = 1, kind = ._Call, text = "f(x" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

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
    }, { { message = "expected `,` or `)`, found `y`", at = "y" } })

    // a missing comma across a newline is still a missing comma
    expect_expression(t, "f(x\ny)", {
        { depth = 0, kind = ._File, text = "f(x\ny)" },
        { depth = 1, kind = ._Call, text = "f(x\ny)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "y" },
    }, { { message = "expected `,` or `)`, found `y`", at = "y" } })

    // an empty argument reports once
    expect_expression(t, "f(, x)", {
        { depth = 0, kind = ._File, text = "f(, x)" },
        { depth = 1, kind = ._Call, text = "f(, x)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected an argument, found `,`", at = "," } })

    expect_expression(t, "f(n = )", {
        { depth = 0, kind = ._File, text = "f(n = )" },
        { depth = 1, kind = ._Call, text = "f(n = )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "n =" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
    }, { { message = "expected an expression, found `)`", at = ")" } })

    // an unclosed `(` ends before the next line indented no deeper than its own, so that line still parses, and so
    // does the block
    expect_expression(t, "@block {\n    g(a b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    g(a b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    g(a b\n    c\n}" },
        { depth = 2, kind = ._Construction, text = "g(a b" },
        { depth = 3, kind = ._Call, text = "g(a" },
        { depth = 4, kind = ._Name_Referenced, text = "g" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected `,` or `)`, found `b`", at = "b" } })

    // recovery skips nested parentheses whole, so their newlines do not stop it
    expect_file(t, "_a :: f(\n    b,\n)\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: f(\n    b,\n)\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: f(\n    b,\n)" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected a declaration, found `_a`", at = "_a" } })
}
