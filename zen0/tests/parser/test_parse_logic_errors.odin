package zen0__tests__parser

import "core:testing"

@(test)
test_parse_logic_errors :: proc(t: ^testing.T) {
    expect_expression(t, "a @and", {
        { depth = 0, kind = ._File, text = "a @and" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @and" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "a @and @or b", {
        { depth = 0, kind = ._File, text = "a @and @or b" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @and" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `@or`", at = "@or" } })

    expect_expression(t, "@and b", {
        { depth = 0, kind = ._File, text = "@and b" },
    }, { { message = "expected an expression, found `@and`", at = "@and" } })

    expect_expression(t, "!", {
        { depth = 0, kind = ._File, text = "!" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "! @and b", {
        { depth = 0, kind = ._File, text = "! @and b" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!" },
    }, { { message = "expected an expression, found `@and`", at = "@and" } })

    // a newline ends the expression
    expect_expression(t, "@block {\n    ok = a @and\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    ok = a @and\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    ok = a @and\n    b\n}" },
        { depth = 2, kind = ._Assignment, text = "ok = a @and" },
        { depth = 3, kind = ._Name_Referenced, text = "ok" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "a @and" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })
}
