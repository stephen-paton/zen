package zen0__tests__parser

import "core:testing"

@(test)
test_parse_operators :: proc(t: ^testing.T) {
    // `*` binds tighter than `+`
    expect_expression(t, "a + b * c", {
        { depth = 0, kind = ._File, text = "a + b * c" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a + b * c" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "b * c" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "1 + 2 * 3", {
        { depth = 0, kind = ._File, text = "1 + 2 * 3" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "1 + 2 * 3" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "2 * 3" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
    })

    // `**` binds tighter than `*`
    expect_expression(t, "2 * 3 ** 2", {
        { depth = 0, kind = ._File, text = "2 * 3 ** 2" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "2 * 3 ** 2" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "3 ** 2" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    // `**` groups from the right
    expect_expression(t, "2 ** 3 ** 2", {
        { depth = 0, kind = ._File, text = "2 ** 3 ** 2" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "2 ** 3 ** 2" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "3 ** 2" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    // every other operator groups from the left
    expect_expression(t, "10 - 4 - 3", {
        { depth = 0, kind = ._File, text = "10 - 4 - 3" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "10 - 4 - 3" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "10 - 4" },
        { depth = 3, kind = ._Literal_Number, text = "10" },
        { depth = 3, kind = ._Literal_Number, text = "4" },
        { depth = 2, kind = ._Literal_Number, text = "3" },
    })

    expect_expression(t, "17 // 5 % 2", {
        { depth = 0, kind = ._File, text = "17 // 5 % 2" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "17 // 5 % 2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "17 // 5" },
        { depth = 3, kind = ._Literal_Number, text = "17" },
        { depth = 3, kind = ._Literal_Number, text = "5" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
    })

    // a wrapping or saturating form binds like its base operator
    expect_expression(t, "a +% b * c", {
        { depth = 0, kind = ._File, text = "a +% b * c" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a +% b * c" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "b * c" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "a -| b +| c", {
        { depth = 0, kind = ._File, text = "a -| b +| c" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a -| b +| c" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a -| b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "a /% b //| c %% d", {
        { depth = 0, kind = ._File, text = "a /% b //| c %% d" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a /% b //| c %% d" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a /% b //| c" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "a /% b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    })

    // a prefix operator binds looser than `**`
    expect_expression(t, "-2 ** 2", {
        { depth = 0, kind = ._File, text = "-2 ** 2" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-2 ** 2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "2 ** 2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    // the right side of `**` can begin with a prefix operator
    expect_expression(t, "2 ** -1", {
        { depth = 0, kind = ._File, text = "2 ** -1" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "2 ** -1" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "2 ** -2 ** 2", {
        { depth = 0, kind = ._File, text = "2 ** -2 ** 2" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "2 ** -2 ** 2" },
        { depth = 2, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-2 ** 2" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "2 ** 2" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
    })

    // a prefix operator binds tighter than every other binary operator
    expect_expression(t, "-a * b", {
        { depth = 0, kind = ._File, text = "-a * b" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "-a * b" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // prefix operators nest (there's no `--` token)
    expect_expression(t, "- -x", {
        { depth = 0, kind = ._File, text = "- -x" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "- -x" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "--x", {
        { depth = 0, kind = ._File, text = "--x" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "--x" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "-%a ** 2", {
        { depth = 0, kind = ._File, text = "-%a ** 2" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-%a ** 2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a ** 2" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "-|x", {
        { depth = 0, kind = ._File, text = "-|x" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-|x" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "a + -|y", {
        { depth = 0, kind = ._File, text = "a + -|y" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a + -|y" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-|y" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    expect_expression(t, "a --|y", {
        { depth = 0, kind = ._File, text = "a --|y" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a --|y" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-|y" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    // after a value, `-` is binary whatever the spacing
    expect_expression(t, "a -x", {
        { depth = 0, kind = ._File, text = "a -x" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a -x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "(a) -x", {
        { depth = 0, kind = ._File, text = "(a) -x" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "(a) -x" },
        { depth = 2, kind = ._Group, text = "(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    // a construction's value takes every arithmetic operator after it
    expect_expression(t, "U8 1 + 2", {
        { depth = 0, kind = ._File, text = "U8 1 + 2" },
        { depth = 1, kind = ._Construction, text = "U8 1 + 2" },
        { depth = 2, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "1 + 2" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "U8 a + U8 b", {
        { depth = 0, kind = ._File, text = "U8 a + U8 b" },
        { depth = 1, kind = ._Construction, text = "U8 a + U8 b" },
        { depth = 2, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a + U8 b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Construction, text = "U8 b" },
        { depth = 4, kind = ._Name_Referenced, text = "U8" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "(U8 a) + (U8 b)", {
        { depth = 0, kind = ._File, text = "(U8 a) + (U8 b)" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "(U8 a) + (U8 b)" },
        { depth = 2, kind = ._Group, text = "(U8 a)" },
        { depth = 3, kind = ._Construction, text = "U8 a" },
        { depth = 4, kind = ._Name_Referenced, text = "U8" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Group, text = "(U8 b)" },
        { depth = 3, kind = ._Construction, text = "U8 b" },
        { depth = 4, kind = ._Name_Referenced, text = "U8" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "a + T x * y", {
        { depth = 0, kind = ._File, text = "a + T x * y" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a + T x * y" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Construction, text = "T x * y" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x * y" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    expect_expression(t, "-T x + y", {
        { depth = 0, kind = ._File, text = "-T x + y" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-T x + y" },
        { depth = 2, kind = ._Construction, text = "T x + y" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x + y" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    // after a type, `-` begins the value of a construction whatever the spacing
    expect_expression(t, "T -x", {
        { depth = 0, kind = ._File, text = "T -x" },
        { depth = 1, kind = ._Construction, text = "T -x" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "T - x", {
        { depth = 0, kind = ._File, text = "T - x" },
        { depth = 1, kind = ._Construction, text = "T - x" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "- x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "T -%x", {
        { depth = 0, kind = ._File, text = "T -%x" },
        { depth = 1, kind = ._Construction, text = "T -%x" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-%x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "@.F64 -x", {
        { depth = 0, kind = ._File, text = "@.F64 -x" },
        { depth = 1, kind = ._Construction, text = "@.F64 -x" },
        { depth = 2, kind = ._MemberAccess, text = "@.F64" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "F64" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "(T) -x", {
        { depth = 0, kind = ._File, text = "(T) -x" },
        { depth = 1, kind = ._Construction, text = "(T) -x" },
        { depth = 2, kind = ._Group, text = "(T)" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // a condition takes operators too
    expect_expression(t, "@if a - b @do { c }", {
        { depth = 0, kind = ._File, text = "@if a - b @do { c }" },
        { depth = 1, kind = ._If, text = "@if a - b @do { c }" },
        { depth = 2, kind = ._IfBranch, text = "@if a - b @do { c }" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "a - b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Block, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })
}
