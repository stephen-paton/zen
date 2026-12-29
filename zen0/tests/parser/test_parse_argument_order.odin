package zen0__tests__parser

import "core:testing"

@(test)
test_parse_argument_order :: proc(t: ^testing.T) {
    // every positional argument comes before the first named one
    expect_expression(t, "f(1, a = 2, b = 3)", {
        { depth = 0, kind = ._File, text = "f(1, a = 2, b = 3)" },
        { depth = 1, kind = ._Call, text = "f(1, a = 2, b = 3)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "a = 2" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Argument, text = "b = 3" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
    })

    // so a positional argument after a named one is reported (and still parsed)
    expect_expression(t, "f(a = 1, 2)", {
        { depth = 0, kind = ._File, text = "f(a = 1, 2)" },
        { depth = 1, kind = ._Call, text = "f(a = 1, 2)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a = 1" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    }, { { message = "a positional argument can't follow a named one", at = "2" } })

    // each one after the first named argument is reported
    expect_expression(t, "f(a = 1, 2, b = 3, 4)", {
        { depth = 0, kind = ._File, text = "f(a = 1, 2, b = 3, 4)" },
        { depth = 1, kind = ._Call, text = "f(a = 1, 2, b = 3, 4)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a = 1" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Argument, text = "b = 3" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
        { depth = 2, kind = ._Argument, text = "4" },
        { depth = 3, kind = ._Literal_Number, text = "4" },
    }, { { message = "a positional argument can't follow a named one", at = "2" }, { message = "a positional argument can't follow a named one", at = "4" } })

    // whatever is called
    expect_expression(t, "a.b(c = 1, 2)", {
        { depth = 0, kind = ._File, text = "a.b(c = 1, 2)" },
        { depth = 1, kind = ._Call, text = "a.b(c = 1, 2)" },
        { depth = 2, kind = ._MemberAccess, text = "a.b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Argument, text = "c = 1" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    }, { { message = "a positional argument can't follow a named one", at = "2" } })

    // the same holds for the arguments of an unsettled postfix step
    expect_expression(t, "@block { a }(n = 1, 2)", {
        { depth = 0, kind = ._File, text = "@block { a }(n = 1, 2)" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "@block { a }(n = 1, 2)" },
        { depth = 2, kind = ._Block, text = "@block { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(n = 1, 2)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "n = 1" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "2" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
    }, { { message = "a positional argument can't follow a named one", at = "2" } })
}
