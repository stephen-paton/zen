package zen0__tests__parser

import "core:testing"

@(test)
test_parse_range_errors :: proc(t: ^testing.T) {
    // a range can't be an end of another range, which is reported at the second range operator, and the range before it
    // is taken as its start
    expect_expression(t, "0..<5..<9", {
        { depth = 0, kind = ._File, text = "0..<5..<9" },
        { depth = 1, kind = ._Range, text = "0..<5..<9" },
        { depth = 2, kind = ._Range, text = "0..<5" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Literal_Number, text = "5" },
        { depth = 2, kind = ._Literal_Number, text = "9" },
    }, { { message = "a range can't be an end of another range", at = "..<" } })

    expect_expression(t, "a....<b", {
        { depth = 0, kind = ._File, text = "a....<b" },
        { depth = 1, kind = ._Range, text = "a....<b" },
        { depth = 2, kind = ._Range, text = "a.." },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "a range can't be an end of another range", at = "..<" } })

    // reported once, however many follow
    expect_expression(t, "0..<5..<9..<12", {
        { depth = 0, kind = ._File, text = "0..<5..<9..<12" },
        { depth = 1, kind = ._Range, text = "0..<5..<9..<12" },
        { depth = 2, kind = ._Range, text = "0..<5..<9" },
        { depth = 3, kind = ._Range, text = "0..<5" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Literal_Number, text = "5" },
        { depth = 3, kind = ._Literal_Number, text = "9" },
        { depth = 2, kind = ._Literal_Number, text = "12" },
    }, { { message = "a range can't be an end of another range", at = "..<" } })

    // `..<` and `..=` need an end
    expect_expression(t, "0..<", {
        { depth = 0, kind = ._File, text = "0..<" },
        { depth = 1, kind = ._Range, text = "0..<" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "f(..=)", {
        { depth = 0, kind = ._File, text = "f(..=)" },
        { depth = 1, kind = ._Call, text = "f(..=)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "..=" },
        { depth = 3, kind = ._Range, text = "..=" },
    }, { { message = "expected an expression, found `)`", at = ")" } })

    // `..` takes no end, so anything after it is left over
    expect_expression(t, "@block {\n    a..b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    a..b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    a..b\n}" },
        { depth = 2, kind = ._Range, text = "a.." },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { { message = "expected a newline, found `b`", at = "b" } })

    // a range is never an operand of arithmetic
    expect_expression(t, "-..<5", {
        { depth = 0, kind = ._File, text = "-..<5" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-" },
    }, { { message = "expected an expression, found `..<`", at = "..<" } })

    expect_expression(t, "x + ..=5", {
        { depth = 0, kind = ._File, text = "x + ..=5" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "x +" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected an expression, found `..=`", at = "..=" } })

    expect_expression(t, "!..<5", {
        { depth = 0, kind = ._File, text = "!..<5" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!" },
    }, { { message = "expected an expression, found `..<`", at = "..<" } })
}
