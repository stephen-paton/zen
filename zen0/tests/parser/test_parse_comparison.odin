package zen0__tests__parser

import "core:testing"

@(test)
test_parse_comparison :: proc(t: ^testing.T) {
    // every comparison operator
    expect_expression(t, "a == b", {
        { depth = 0, kind = ._File, text = "a == b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a == b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a != b", {
        { depth = 0, kind = ._File, text = "a != b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a != b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a < b", {
        { depth = 0, kind = ._File, text = "a < b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a < b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a <= b", {
        { depth = 0, kind = ._File, text = "a <= b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a <= b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a > b", {
        { depth = 0, kind = ._File, text = "a > b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a > b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a >= b", {
        { depth = 0, kind = ._File, text = "a >= b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a >= b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // a run of comparisons is one chain
    expect_expression(t, "0 <= i < count", {
        { depth = 0, kind = ._File, text = "0 <= i < count" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "0 <= i < count" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Name_Referenced, text = "i" },
        { depth = 2, kind = ._Name_Referenced, text = "count" },
    })

    expect_expression(t, "a == b == c", {
        { depth = 0, kind = ._File, text = "a == b == c" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a == b == c" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "x > 0 == y > 0", {
        { depth = 0, kind = ._File, text = "x > 0 == y > 0" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "x > 0 == y > 0" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
    })

    // comparisons bind looser than every arithmetic operator
    expect_expression(t, "index + 1 < count", {
        { depth = 0, kind = ._File, text = "index + 1 < count" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "index + 1 < count" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "index + 1" },
        { depth = 3, kind = ._Name_Referenced, text = "index" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Name_Referenced, text = "count" },
    })

    expect_expression(t, "n % 2 == 0", {
        { depth = 0, kind = ._File, text = "n % 2 == 0" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "n % 2 == 0" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "n % 2" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
    })

    expect_expression(t, "-a ** 2 >= b * c", {
        { depth = 0, kind = ._File, text = "-a ** 2 >= b * c" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "-a ** 2 >= b * c" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-a ** 2" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "a ** 2" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "b * c" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    // a construction's value stops at a comparison
    expect_expression(t, "@.U32 r < limit", {
        { depth = 0, kind = ._File, text = "@.U32 r < limit" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "@.U32 r < limit" },
        { depth = 2, kind = ._Construction, text = "@.U32 r" },
        { depth = 3, kind = ._MemberAccess, text = "@.U32" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "U32" },
        { depth = 3, kind = ._Name_Referenced, text = "r" },
        { depth = 2, kind = ._Name_Referenced, text = "limit" },
    })

    expect_expression(t, "@.U32 r + 1 < limit", {
        { depth = 0, kind = ._File, text = "@.U32 r + 1 < limit" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "@.U32 r + 1 < limit" },
        { depth = 2, kind = ._Construction, text = "@.U32 r + 1" },
        { depth = 3, kind = ._MemberAccess, text = "@.U32" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "U32" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "r + 1" },
        { depth = 4, kind = ._Name_Referenced, text = "r" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Name_Referenced, text = "limit" },
    })

    expect_expression(t, "0 <= @.I64 i < n", {
        { depth = 0, kind = ._File, text = "0 <= @.I64 i < n" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "0 <= @.I64 i < n" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Construction, text = "@.I64 i" },
        { depth = 3, kind = ._MemberAccess, text = "@.I64" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "I64" },
        { depth = 3, kind = ._Name_Referenced, text = "i" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    // so converting the result of a comparison needs a group
    expect_expression(t, "@.I32 (x < 0)", {
        { depth = 0, kind = ._File, text = "@.I32 (x < 0)" },
        { depth = 1, kind = ._Construction, text = "@.I32 (x < 0)" },
        { depth = 2, kind = ._MemberAccess, text = "@.I32" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Group, text = "(x < 0)" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "x < 0" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
    })

    // an unsettled run stops at a comparison too
    expect_expression(t, "f(a) - 1 < b", {
        { depth = 0, kind = ._File, text = "f(a) - 1 < b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "f(a) - 1 < b" },
        { depth = 2, kind = ._Unsettled_Operators, text = "f(a) - 1" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "b < f(a) - 1", {
        { depth = 0, kind = ._File, text = "b < f(a) - 1" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "b < f(a) - 1" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Unsettled_Operators, text = "f(a) - 1" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    // a group, an argument, a list item, a condition and a value all take comparisons
    expect_expression(t, "(a < b) == (c < d)", {
        { depth = 0, kind = ._File, text = "(a < b) == (c < d)" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "(a < b) == (c < d)" },
        { depth = 2, kind = ._Group, text = "(a < b)" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a < b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Group, text = "(c < d)" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "c < d" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "f(a == b, n = c != d)", {
        { depth = 0, kind = ._File, text = "f(a == b, n = c != d)" },
        { depth = 1, kind = ._Call, text = "f(a == b, n = c != d)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a == b" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a == b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Argument, text = "n = c != d" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "c != d" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "{ a < b, c }", {
        { depth = 0, kind = ._File, text = "{ a < b, c }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a < b, c }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a < b" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a < b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@if a < b @do { c } @elif a == b @do { d }", {
        { depth = 0, kind = ._File, text = "@if a < b @do { c } @elif a == b @do { d }" },
        { depth = 1, kind = ._If, text = "@if a < b @do { c } @elif a == b @do { d }" },
        { depth = 2, kind = ._Branch_If, text = "@if a < b @do { c }" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a < b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Branch_If, text = "@elif a == b @do { d }" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "a == b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    expect_file(t, "is_even :: n % 2 == 0", {
        { depth = 0, kind = ._File, text = "is_even :: n % 2 == 0" },
        { depth = 1, kind = ._Declaration, text = "is_even :: n % 2 == 0" },
        { depth = 2, kind = ._Name_Declared, text = "is_even" },
        { depth = 2, kind = ._Operation_Binary_Comparison, text = "n % 2 == 0" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "n % 2" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
    })

    expect_expression(t, "@block { done = count >= limit }", {
        { depth = 0, kind = ._File, text = "@block { done = count >= limit }" },
        { depth = 1, kind = ._Block, text = "@block { done = count >= limit }" },
        { depth = 2, kind = ._Assignment, text = "done = count >= limit" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "count >= limit" },
        { depth = 4, kind = ._Name_Referenced, text = "count" },
        { depth = 4, kind = ._Name_Referenced, text = "limit" },
    })

    // inside `( )`, a chain can run across lines
    expect_expression(t, "(0 <= i\n    < count)", {
        { depth = 0, kind = ._File, text = "(0 <= i\n    < count)" },
        { depth = 1, kind = ._Group, text = "(0 <= i\n    < count)" },
        { depth = 2, kind = ._Operation_Binary_Comparison, text = "0 <= i\n    < count" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Name_Referenced, text = "i" },
        { depth = 3, kind = ._Name_Referenced, text = "count" },
    })
}
