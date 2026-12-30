package zen0__tests__parser

import "core:testing"

@(test)
test_parse_unsettled_postfix :: proc(t: ^testing.T) {
    // a `(` after something that may be a type or a value takes every postfix step after it, ungrouped
    expect_expression(t, "g(a)(x, n = b).y(z)", {
        { depth = 0, kind = ._File, text = "g(a)(x, n = b).y(z)" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "g(a)(x, n = b).y(z)" },
        { depth = 2, kind = ._Call, text = "g(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x, n = b)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "n = b" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(z)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "z" },
        { depth = 4, kind = ._Name_Referenced, text = "z" },
    })

    expect_expression(t, "@block { a }(x)", {
        { depth = 0, kind = ._File, text = "@block { a }(x)" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "@block { a }(x)" },
        { depth = 2, kind = ._Block, text = "@block { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    })

    // a group around something that may be either may be either too
    expect_expression(t, "(g(a))(x)", {
        { depth = 0, kind = ._File, text = "(g(a))(x)" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "(g(a))(x)" },
        { depth = 2, kind = ._Group, text = "(g(a))" },
        { depth = 3, kind = ._Call, text = "g(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "g" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    })

    // it may be a type, so a value after it constructs
    expect_expression(t, "g(a)(x).y w", {
        { depth = 0, kind = ._File, text = "g(a)(x).y w" },
        { depth = 1, kind = ._Construction, text = "g(a)(x).y w" },
        { depth = 2, kind = ._Unsettled_Postfix, text = "g(a)(x).y" },
        { depth = 3, kind = ._Call, text = "g(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "g" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 4, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "w" },
    })

    // in a condition, `@do` still begins the body
    expect_expression(t, "@if g(a)(x) @do { b }", {
        { depth = 0, kind = ._File, text = "@if g(a)(x) @do { b }" },
        { depth = 1, kind = ._If, text = "@if g(a)(x) @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if g(a)(x) @do { b }" },
        { depth = 3, kind = ._Unsettled_Postfix, text = "g(a)(x)" },
        { depth = 4, kind = ._Call, text = "g(a)" },
        { depth = 5, kind = ._Name_Referenced, text = "g" },
        { depth = 5, kind = ._Argument, text = "a" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 5, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })
}
