package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_parse_brace_literal_errors :: proc(t: ^testing.T) {
    expect_expression(t, "{ _a", {
        { depth = 0, kind = ._File, text = "{ _a" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    }, { parser.Problem_Expected { tokens = { ._Brace_Close } } })

    expect_expression(t, "{ _a,\n", {
        { depth = 0, kind = ._File, text = "{ _a,\n" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a,\n" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    }, { parser.Problem_Expected { tokens = { ._Brace_Close } } })

    // a missing comma reports once, and the next item still parses
    expect_expression(t, "{ _a _b, _c }", {
        { depth = 0, kind = ._File, text = "{ _a _b, _c }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a _b, _c }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "_b" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_c" },
        { depth = 3, kind = ._Name_Referenced, text = "_c" },
    }, { parser.Problem_Expected { tokens = { ._Comma, ._Brace_Close } } })

    // a missing comma across a newline is still a missing comma
    expect_expression(t, "{ _a\n_b }", {
        { depth = 0, kind = ._File, text = "{ _a\n_b }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a\n_b }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "_b" },
    }, { parser.Problem_Expected { tokens = { ._Comma, ._Brace_Close } } })

    // an empty item reports once
    expect_expression(t, "{ , }", {
        { depth = 0, kind = ._File, text = "{ , }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ , }" },
    }, { parser.Problem_Expected { categories = { ._Item } } })

    expect_expression(t, "{ _a,, _b }", {
        { depth = 0, kind = ._File, text = "{ _a,, _b }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a,, _b }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { parser.Problem_Expected { categories = { ._Item } } })

    // a bad item is wrapped up to the next comma
    expect_expression(t, "{ : x, _b }", {
        { depth = 0, kind = ._File, text = "{ : x, _b }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ : x, _b }" },
        { depth = 2, kind = ._Error, text = ": x" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { parser.Problem_Expected { categories = { ._Item } } })

    // recovery skips nested braces whole, so their commas and closers do not stop it
    expect_expression(t, "{ _a { x, y } z, _b }", {
        { depth = 0, kind = ._File, text = "{ _a { x, y } z, _b }" },
        { depth = 1, kind = ._BraceLiteral, text = "{ _a { x, y } z, _b }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
        { depth = 2, kind = ._Error, text = "{ x, y } z" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "_b" },
        { depth = 3, kind = ._Name_Referenced, text = "_b" },
    }, { parser.Problem_Expected { tokens = { ._Comma, ._Brace_Close } } })
}
