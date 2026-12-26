package zen0__tests__parser

import "core:testing"

@(test)
test_parse_comparison_errors :: proc(t: ^testing.T) {
    expect_expression(t, "a <", {
        { depth = 0, kind = ._File, text = "a <" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a <" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "a < < b", {
        { depth = 0, kind = ._File, text = "a < < b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a <" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `<`", at = "<" } })

    expect_expression(t, "a < b <", {
        { depth = 0, kind = ._File, text = "a < b <" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a < b <" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "< a", {
        { depth = 0, kind = ._File, text = "< a" },
    }, { { message = "expected an expression, found `<`", at = "<" } })

    // a newline ends the chain
    expect_expression(t, "@block {\n    ok = a <\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    ok = a <\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    ok = a <\n    b\n}" },
        { depth = 2, kind = ._Assignment, text = "ok = a <" },
        { depth = 3, kind = ._Name_Referenced, text = "ok" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a <" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })
}
