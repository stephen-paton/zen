package zen0__tests__parser

import "core:testing"

@(test)
test_parse_brace_literal_errors :: proc(t: ^testing.T) {
    expect_expression(t, "{ _a", {
        { depth = 0, kind = ._File, text = "{ _a" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    }, { { message = "expected `}`, found the end of the file", at = "" } })

    expect_expression(t, "{ _a,\n", {
        { depth = 0, kind = ._File, text = "{ _a,\n" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a," },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    }, { { message = "expected `}`, found the end of the file", at = "" } })

    // a missing comma reports once, and the next list item still parses
    expect_expression(t, "{ _a _b, _c }", {
        { depth = 0, kind = ._File, text = "{ _a _b, _c }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a _b, _c }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "_b" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_c" },
        { depth = 3, kind = ._Name_Referenced, text = "_c" },
    }, { { message = "expected `,` or `}`, found `_b`", at = "_b" } })

    // a missing comma across a newline is still a missing comma
    expect_expression(t, "{ _a\n_b }", {
        { depth = 0, kind = ._File, text = "{ _a\n_b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a\n_b }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "_b" },
    }, { { message = "expected `,` or `}`, found `_b`", at = "_b" } })

    // an empty list item reports once
    expect_expression(t, "{ , }", {
        { depth = 0, kind = ._File, text = "{ , }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ , }" },
    }, { { message = "expected a list item, found `,`", at = "," } })

    expect_expression(t, "{ _a,, _b }", {
        { depth = 0, kind = ._File, text = "{ _a,, _b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a,, _b }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { { message = "expected a list item, found `,`", at = "," } })

    // a bad list item is wrapped up to the next comma
    expect_expression(t, "{ : x, _b }", {
        { depth = 0, kind = ._File, text = "{ : x, _b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ : x, _b }" },
        { depth = 2, kind = ._Error, text = ": x" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { { message = "expected a list item, found `:`", at = ":" } })

    // recovery skips nested braces whole, so their commas and closers do not stop it
    expect_expression(t, "{ _a { x, y } z, _b }", {
        { depth = 0, kind = ._File, text = "{ _a { x, y } z, _b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _a { x, y } z, _b }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "{ x, y } z" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { { message = "expected `,` or `}`, found `{`", at = "{" } })

    // recovery stops at an enclosing `)` when the `}` is missing, so the call and the next line still parse
    expect_file(t, "f :: g({ _a _b )\nh :: d", {
        { depth = 0, kind = ._File, text = "f :: g({ _a _b )\nh :: d" },
        { depth = 1, kind = ._Declaration, text = "f :: g({ _a _b )" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Call, text = "g({ _a _b )" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "{ _a _b" },
        { depth = 4, kind = ._Literal_Brace, text = "{ _a _b" },
        { depth = 5, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 6, kind = ._Name_Referenced, text = "_a" },
        { depth = 5, kind = ._Error, text = "_b" },
        { depth = 1, kind = ._Declaration, text = "h :: d" },
        { depth = 2, kind = ._Name_Declared, text = "h" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected `,` or `}`, found `_b`", at = "_b" }, { message = "expected `}`, found `)`", at = ")" } })

    expect_expression(t, "g({ _a, )", {
        { depth = 0, kind = ._File, text = "g({ _a, )" },
        { depth = 1, kind = ._Call, text = "g({ _a, )" },
        { depth = 2, kind = ._Name_Referenced, text = "g" },
        { depth = 2, kind = ._Argument, text = "{ _a," },
        { depth = 3, kind = ._Literal_Brace, text = "{ _a," },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 5, kind = ._Name_Referenced, text = "_a" },
    }, { { message = "expected `}`, found `)`", at = ")" } })
}
