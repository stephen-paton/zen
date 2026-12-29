package zen0__tests__parser

import "core:testing"

@(test)
test_parse_unsettled_operators :: proc(t: ^testing.T) {
    // something that may be a type or a value, then `-`, `-%` or `-|`, has two readings, so the expression is left
    // ungrouped
    expect_expression(t, "len(a) - 1", {
        { depth = 0, kind = ._File, text = "len(a) - 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "len(a) - 1" },
        { depth = 2, kind = ._Call, text = "len(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "len" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "len(a) -% 1", {
        { depth = 0, kind = ._File, text = "len(a) -% 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "len(a) -% 1" },
        { depth = 2, kind = ._Call, text = "len(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "len" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "len(a) -| 1", {
        { depth = 0, kind = ._File, text = "len(a) -| 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "len(a) -| 1" },
        { depth = 2, kind = ._Call, text = "len(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "len" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "@block { a } - 1", {
        { depth = 0, kind = ._File, text = "@block { a } - 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "@block { a } - 1" },
        { depth = 2, kind = ._Block, text = "@block { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "f(a)(b) - 1", {
        { depth = 0, kind = ._File, text = "f(a)(b) - 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a)(b) - 1" },
        { depth = 2, kind = ._Unsettled_Postfix, text = "f(a)(b)" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Unsettled_Parens, text = "(b)" },
        { depth = 4, kind = ._Unsettled_ParenListItem, text = "b" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    // the node covers the whole expression, from its start
    expect_expression(t, "a * f(b) - c + d", {
        { depth = 0, kind = ._File, text = "a * f(b) - c + d" },
        { depth = 1, kind = ._Unsettled_Operators, text = "a * f(b) - c + d" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Call, text = "f(b)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "2 ** f(a) - 1", {
        { depth = 0, kind = ._File, text = "2 ** f(a) - 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "2 ** f(a) - 1" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "-f(a) - x", {
        { depth = 0, kind = ._File, text = "-f(a) - x" },
        { depth = 1, kind = ._Unsettled_Operators, text = "-f(a) - x" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // a grouping closed off before that point is kept
    expect_expression(t, "a * b + f(c) - d", {
        { depth = 0, kind = ._File, text = "a * b + f(c) - d" },
        { depth = 1, kind = ._Unsettled_Operators, text = "a * b + f(c) - d" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a * b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Call, text = "f(c)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "c" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    })

    // after it, only prefix operators and `**` group (the readings agree on them)
    expect_expression(t, "f(a) - x ** 2", {
        { depth = 0, kind = ._File, text = "f(a) - x ** 2" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a) - x ** 2" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "x ** 2" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "f(a) - -x", {
        { depth = 0, kind = ._File, text = "f(a) - -x" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a) - -x" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "f(a) - x * y", {
        { depth = 0, kind = ._File, text = "f(a) - x * y" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a) - x * y" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    expect_expression(t, "f(a) - T x + y", {
        { depth = 0, kind = ._File, text = "f(a) - T x + y" },
        { depth = 1, kind = ._Unsettled_Operators, text = "f(a) - T x + y" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Construction, text = "T x + y" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x + y" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    // one node holds every such point
    expect_expression(t, "len(a) - len(b) - 1", {
        { depth = 0, kind = ._File, text = "len(a) - len(b) - 1" },
        { depth = 1, kind = ._Unsettled_Operators, text = "len(a) - len(b) - 1" },
        { depth = 2, kind = ._Call, text = "len(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "len" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Call, text = "len(b)" },
        { depth = 3, kind = ._Name_Referenced, text = "len" },
        { depth = 3, kind = ._Argument, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    // an inner expression is unsettled on its own
    expect_expression(t, "T f(a) - x", {
        { depth = 0, kind = ._File, text = "T f(a) - x" },
        { depth = 1, kind = ._Construction, text = "T f(a) - x" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Unsettled_Operators, text = "f(a) - x" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "(f(a) - 1)", {
        { depth = 0, kind = ._File, text = "(f(a) - 1)" },
        { depth = 1, kind = ._Group, text = "(f(a) - 1)" },
        { depth = 2, kind = ._Unsettled_Operators, text = "f(a) - 1" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    // any other operator has one reading
    expect_expression(t, "f(a) + 1", {
        { depth = 0, kind = ._File, text = "f(a) + 1" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "f(a) + 1" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    // and so does any other value (a construction)
    expect_expression(t, "f(a) x - 1", {
        { depth = 0, kind = ._File, text = "f(a) x - 1" },
        { depth = 1, kind = ._Construction, text = "f(a) x - 1" },
        { depth = 2, kind = ._Call, text = "f(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "x - 1" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })
}
