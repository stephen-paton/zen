package zen0__tests__parser

import "core:testing"

@(test)
test_parse_range :: proc(t: ^testing.T) {
    // every range form is one `_Range`, its children the ends it has
    expect_expression(t, "0..<n", {
        { depth = 0, kind = ._File, text = "0..<n" },
        { depth = 1, kind = ._Range, text = "0..<n" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    expect_expression(t, "0..=n", {
        { depth = 0, kind = ._File, text = "0..=n" },
        { depth = 1, kind = ._Range, text = "0..=n" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    expect_expression(t, "a..", {
        { depth = 0, kind = ._File, text = "a.." },
        { depth = 1, kind = ._Range, text = "a.." },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "..<n", {
        { depth = 0, kind = ._File, text = "..<n" },
        { depth = 1, kind = ._Range, text = "..<n" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    expect_expression(t, "..=n", {
        { depth = 0, kind = ._File, text = "..=n" },
        { depth = 1, kind = ._Range, text = "..=n" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    expect_expression(t, "..", {
        { depth = 0, kind = ._File, text = ".." },
        { depth = 1, kind = ._Range, text = ".." },
    })

    // a range binds looser than arithmetic
    expect_expression(t, "0..<n + 1", {
        { depth = 0, kind = ._File, text = "0..<n + 1" },
        { depth = 1, kind = ._Range, text = "0..<n + 1" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "n + 1" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "a * 2..=b - 1", {
        { depth = 0, kind = ._File, text = "a * 2..=b - 1" },
        { depth = 1, kind = ._Range, text = "a * 2..=b - 1" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a * 2" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "b - 1" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "-a..<b", {
        { depth = 0, kind = ._File, text = "-a..<b" },
        { depth = 1, kind = ._Range, text = "-a..<b" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // `!` applies only to the arithmetic after it, so it binds tighter than a range
    expect_expression(t, "!a..<b", {
        { depth = 0, kind = ._File, text = "!a..<b" },
        { depth = 1, kind = ._Range, text = "!a..<b" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // and tighter than a comparison, which joins whole ranges
    expect_expression(t, "i == 0..<n", {
        { depth = 0, kind = ._File, text = "i == 0..<n" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "i == 0..<n" },
        { depth = 2, kind = ._Name_Referenced, text = "i" },
        { depth = 2, kind = ._Range, text = "0..<n" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
    })

    expect_expression(t, "a..<b < c..=d", {
        { depth = 0, kind = ._File, text = "a..<b < c..=d" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "a..<b < c..=d" },
        { depth = 2, kind = ._Range, text = "a..<b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Range, text = "c..=d" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "a..<b @and c..", {
        { depth = 0, kind = ._File, text = "a..<b @and c.." },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a..<b @and c.." },
        { depth = 2, kind = ._Range, text = "a..<b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Range, text = "c.." },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    // a construction takes only arithmetic, so a range after one starts from it
    expect_expression(t, "U8 0..=255", {
        { depth = 0, kind = ._File, text = "U8 0..=255" },
        { depth = 1, kind = ._Range, text = "U8 0..=255" },
        { depth = 2, kind = ._Construction, text = "U8 0" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Literal_Number, text = "255" },
    })

    // and a range operator never begins a construction's value, so a range after a type starts from it
    expect_expression(t, "T..<n", {
        { depth = 0, kind = ._File, text = "T..<n" },
        { depth = 1, kind = ._Range, text = "T..<n" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Name_Referenced, text = "n" },
    })

    // an unsettled expression is closed off before the range
    expect_expression(t, "len(a) - 1..<5", {
        { depth = 0, kind = ._File, text = "len(a) - 1..<5" },
        { depth = 1, kind = ._Range, text = "len(a) - 1..<5" },
        { depth = 2, kind = ._Unsettled_Operators, text = "len(a) - 1" },
        { depth = 3, kind = ._Call, text = "len(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "len" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Literal_Number, text = "5" },
    })

    // postfix steps belong to the ends
    expect_expression(t, "a.b..<c.d", {
        { depth = 0, kind = ._File, text = "a.b..<c.d" },
        { depth = 1, kind = ._Range, text = "a.b..<c.d" },
        { depth = 2, kind = ._MemberAccess, text = "a.b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._MemberAccess, text = "c.d" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "f(x)..<g(y)", {
        { depth = 0, kind = ._File, text = "f(x)..<g(y)" },
        { depth = 1, kind = ._Range, text = "f(x)..<g(y)" },
        { depth = 2, kind = ._Call, text = "f(x)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Call, text = "g(y)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "y" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    // `..` takes no end, so it stops before whatever follows
    expect_expression(t, "f(0.., ..)", {
        { depth = 0, kind = ._File, text = "f(0.., ..)" },
        { depth = 1, kind = ._Call, text = "f(0.., ..)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "0.." },
        { depth = 3, kind = ._Range, text = "0.." },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Argument, text = ".." },
        { depth = 3, kind = ._Range, text = ".." },
    })

    expect_expression(t, "{ 0..<5, a.., .. }", {
        { depth = 0, kind = ._File, text = "{ 0..<5, a.., .. }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ 0..<5, a.., .. }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "0..<5" },
        { depth = 3, kind = ._Range, text = "0..<5" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Literal_Number, text = "5" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a.." },
        { depth = 3, kind = ._Range, text = "a.." },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = ".." },
        { depth = 3, kind = ._Range, text = ".." },
    })

    // a group around a range makes it an end of another (left to the checker)
    expect_expression(t, "(0..<5)..<9", {
        { depth = 0, kind = ._File, text = "(0..<5)..<9" },
        { depth = 1, kind = ._Range, text = "(0..<5)..<9" },
        { depth = 2, kind = ._Group, text = "(0..<5)" },
        { depth = 3, kind = ._Range, text = "0..<5" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Literal_Number, text = "5" },
        { depth = 2, kind = ._Literal_Number, text = "9" },
    })

    expect_expression(t, "0..<(a..)", {
        { depth = 0, kind = ._File, text = "0..<(a..)" },
        { depth = 1, kind = ._Range, text = "0..<(a..)" },
        { depth = 2, kind = ._Literal_Number, text = "0" },
        { depth = 2, kind = ._Group, text = "(a..)" },
        { depth = 3, kind = ._Range, text = "a.." },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // and lets a range take postfix steps
    expect_expression(t, "(0..<n).contains(x)", {
        { depth = 0, kind = ._File, text = "(0..<n).contains(x)" },
        { depth = 1, kind = ._Call, text = "(0..<n).contains(x)" },
        { depth = 2, kind = ._MemberAccess, text = "(0..<n).contains" },
        { depth = 3, kind = ._Group, text = "(0..<n)" },
        { depth = 4, kind = ._Range, text = "0..<n" },
        { depth = 5, kind = ._Literal_Number, text = "0" },
        { depth = 5, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Name_Referenced, text = "contains" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // a range is a value, so it can be declared
    expect_file(t, "span :: 0..<10", {
        { depth = 0, kind = ._File, text = "span :: 0..<10" },
        { depth = 1, kind = ._Declaration, text = "span :: 0..<10" },
        { depth = 2, kind = ._Name_Declared, text = "span" },
        { depth = 2, kind = ._Range, text = "0..<10" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Literal_Number, text = "10" },
    })
}
