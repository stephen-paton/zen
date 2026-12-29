package zen0__tests__parser

import "core:testing"

@(test)
test_parse_number :: proc(t: ^testing.T) {
    expect_expression(t, "1", {
        { depth = 0, kind = ._File, text = "1" },
        { depth = 1, kind = ._Literal_Number, text = "1" },
    })

    // every number form is one literal
    expect_expression(t, "0h1.8x2p-3", {
        { depth = 0, kind = ._File, text = "0h1.8x2p-3" },
        { depth = 1, kind = ._Literal_Number, text = "0h1.8x2p-3" },
    })

    // a malformed number is still a literal (the lexer has already reported it)
    expect_expression(t, "0b102", {
        { depth = 0, kind = ._File, text = "0b102" },
        { depth = 1, kind = ._Literal_Number, text = "0b102" },
    })

    expect_file(t, "a :: 1", {
        { depth = 0, kind = ._File, text = "a :: 1" },
        { depth = 1, kind = ._Declaration, text = "a :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    // a number is a value, so it can be the value of a construction
    expect_expression(t, "Point 1", {
        { depth = 0, kind = ._File, text = "Point 1" },
        { depth = 1, kind = ._Construction, text = "Point 1" },
        { depth = 2, kind = ._Name_Referenced, text = "Point" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "f(1, 0h10)", {
        { depth = 0, kind = ._File, text = "f(1, 0h10)" },
        { depth = 1, kind = ._Call, text = "f(1, 0h10)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "0h10" },
        { depth = 3, kind = ._Literal_Number, text = "0h10" },
    })

    expect_expression(t, "{ 1, 2 }", {
        { depth = 0, kind = ._File, text = "{ 1, 2 }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ 1, 2 }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    // a member of a number is reached through a group
    expect_expression(t, "(1).abs", {
        { depth = 0, kind = ._File, text = "(1).abs" },
        { depth = 1, kind = ._MemberAccess, text = "(1).abs" },
        { depth = 2, kind = ._Group, text = "(1)" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Name_Referenced, text = "abs" },
    })

    // a `(` after a number is a call, like after any value (whether it can be called is decided later)
    expect_expression(t, "1(2)", {
        { depth = 0, kind = ._File, text = "1(2)" },
        { depth = 1, kind = ._Call, text = "1(2)" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Argument, text = "2" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })
}
