package zen0__tests__parser

import "core:testing"

@(test)
test_parse_give_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@do { @give }", {
        { depth = 0, kind = ._File, text = "@do { @give }" },
        { depth = 1, kind = ._Block, text = "@do { @give }" },
        { depth = 2, kind = ._Give, text = "@give" },
    }, { { message = "expected an expression, found `}`", at = "}" } })

    expect_expression(t, "@do {\n    @give\n    a\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    @give\n    a\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    @give\n    a\n}" },
        { depth = 2, kind = ._Give, text = "@give" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // recovery stays inside the give, and the next line still parses
    expect_expression(t, "@do {\n    @give : a\n    b\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    @give : a\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    @give : a\n    b\n}" },
        { depth = 2, kind = ._Give, text = "@give : a" },
        { depth = 3, kind = ._Error, text = ": a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected an expression, found `:`", at = ":" } })

    // a give is a line, not an expression
    expect_expression(t, "@do { x := @give a }", {
        { depth = 0, kind = ._File, text = "@do { x := @give a }" },
        { depth = 1, kind = ._Block, text = "@do { x := @give a }" },
        { depth = 2, kind = ._Declaration, text = "x := @give a" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Error, text = "@give a" },
    }, { { message = "expected an expression, found `@give`", at = "@give" } })

    // only declarations are allowed at the top level
    expect_file(t, "@give a\nx :: b", {
        { depth = 0, kind = ._File, text = "@give a\nx :: b" },
        { depth = 1, kind = ._Error, text = "@give a" },
        { depth = 1, kind = ._Declaration, text = "x :: b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected a declaration, found `@give`", at = "@give" } })
}
