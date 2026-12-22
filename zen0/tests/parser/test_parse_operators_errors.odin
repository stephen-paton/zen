package zen0__tests__parser

import "core:testing"

@(test)
test_parse_operators_errors :: proc(t: ^testing.T) {
    expect_expression(t, "a +", {
        { depth = 0, kind = ._File, text = "a +" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a +" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "a + * b", {
        { depth = 0, kind = ._File, text = "a + * b" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a +" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `*`", at = "*" } })

    expect_expression(t, "-", {
        { depth = 0, kind = ._File, text = "-" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "a ** +", {
        { depth = 0, kind = ._File, text = "a ** +" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a **" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `+`", at = "+" } })

    expect_expression(t, "f(a) -", {
        { depth = 0, kind = ._File, text = "f(a) -" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a) -" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })
}
