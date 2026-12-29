package zen0__tests__parser

import "core:testing"

@(test)
test_parse_brace_literal :: proc(t: ^testing.T) {
    expect_expression(t, "{}", {
        { depth = 0, kind = ._File, text = "{}" },
        { depth = 1, kind = ._Literal_Brace, text = "{}" },
    })

    expect_expression(t, "{ _a }", {
        { depth = 0, kind = ._File, text = "{ _a }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    })

    expect_expression(t, "{ _a, _b }", {
        { depth = 0, kind = ._File, text = "{ _a, _b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a, _b }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    })

    // the trailing comma is optional
    expect_expression(t, "{ _a, _b, }", {
        { depth = 0, kind = ._File, text = "{ _a, _b, }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a, _b, }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    })

    // newlines between list items and around commas mean nothing
    expect_expression(t, "{\n    _a,\n    _b,\n}", {
        { depth = 0, kind = ._File, text = "{\n    _a,\n    _b,\n}" },
        { depth = 1, kind = ._Literal_Brace, text = "{\n    _a,\n    _b,\n}" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    })

    expect_expression(t, "{\n    _a\n}", {
        { depth = 0, kind = ._File, text = "{\n    _a\n}" },
        { depth = 1, kind = ._Literal_Brace, text = "{\n    _a\n}" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    })

    // list items are whole expressions, including nested literals
    expect_expression(t, "{ U8 x, { _a } }", {
        { depth = 0, kind = ._File, text = "{ U8 x, { _a } }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ U8 x, { _a } }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "U8 x" },
        { depth = 3, kind = ._Construction, text = "U8 x" },
        { depth = 4, kind = ._Name_Referenced, text = "U8" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "{ _a }" },
        { depth = 3, kind = ._Literal_Brace, text = "{ _a }" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 5, kind = ._Name_Referenced, text = "_a" },
    })

    // the milestone form
    expect_expression(t, "@.Enum { _a, _b }", {
        { depth = 0, kind = ._File, text = "@.Enum { _a, _b }" },
        { depth = 1, kind = ._Construction, text = "@.Enum { _a, _b }" },
        { depth = 2, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Enum" },
        { depth = 2, kind = ._Literal_Brace, text = "{ _a, _b }" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 4, kind = ._Name_Referenced, text = "_a" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 4, kind = ._Name_Referenced, text = "_b" },
    })
}
