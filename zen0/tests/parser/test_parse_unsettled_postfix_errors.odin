package zen0__tests__parser

import "core:testing"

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
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected a name, found the end of the file", at = "" } })

    expect_expression(t, "g(a)(x", {
        { depth = 0, kind = ._File, text = "g(a)(x" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)(x" },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected `)`, found the end of the file", at = "" } })

    // a missing list item is reported as just that, since its role isn't known until the step is settled
    expect_expression(t, "g(a)(, x)", {
        { depth = 0, kind = ._File, text = "g(a)(, x)" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)(, x)" },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(, x)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected a list item, found `,`", at = "," } })

    expect_expression(t, "g(a)[, x]", {
        { depth = 0, kind = ._File, text = "g(a)[, x]" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)[, x]" },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[, x]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected a list item, found `,`", at = "," } })
}
