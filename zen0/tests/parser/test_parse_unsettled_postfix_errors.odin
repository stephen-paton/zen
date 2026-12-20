package zen0__tests__parser

import "core:testing"

import "../../src/shared"

@(test)
test_parse_unsettled_postfix_errors :: proc(t: ^testing.T) {
    // a missing name in a step reports once
    expect_expression(t, "g(a)(x).", {
        { depth = 0, kind = ._File, text = "g(a)(x)." },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)(x)." },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 3, kind = ._Unsettled_ParenItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { shared.Problem_Expected { categories = { ._Name } } })

    expect_expression(t, "g(a)(x", {
        { depth = 0, kind = ._File, text = "g(a)(x" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)(x" },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x" },
        { depth = 3, kind = ._Unsettled_ParenItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { shared.Problem_Expected { tokens = { ._Paren_Close } } })
}
