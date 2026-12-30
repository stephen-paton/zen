package zen0__tests__parser

import "core:testing"

@(test)
test_parse_newlines_lists :: proc(t: ^testing.T) {
    // in a brace literal, a list item ends with its line, so a missing comma before a negative list item is an error
    // (not `{ 1 - 2, 3 }`)
    expect_expression(t, "{ 1\n    -2, 3 }", {
        { depth = 0, kind = ._File, text = "{ 1\n    -2, 3 }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ 1\n    -2, 3 }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Error, text = "-2" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "3" },
        { depth = 3, kind = ._Literal_Number, text = "3" },
    }, { { message = "expected `,` or `}`, found `-`", at = "-" } })

    // and the same in a call's arguments
    expect_expression(t, "f(a\n    - b)", {
        { depth = 0, kind = ._File, text = "f(a\n    - b)" },
        { depth = 1, kind = ._Call, text = "f(a\n    - b)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "- b" },
    }, { { message = "expected `,` or `)`, found `-`", at = "-" } })

    // a comma may still start the next line
    expect_expression(t, "{\n    a\n    , b\n}", {
        { depth = 0, kind = ._File, text = "{\n    a\n    , b\n}" },
        { depth = 1, kind = ._Literal_Brace, text = "{\n    a\n    , b\n}" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })

    // a `|"` line runs to the end of its line, so a comma after a `|"` list item goes on the next line
    expect_expression(t, "f(\n    |\"one\n    |\"two\n    , x,\n)", {
        { depth = 0, kind = ._File, text = "f(\n    |\"one\n    |\"two\n    , x,\n)" },
        { depth = 1, kind = ._Call, text = "f(\n    |\"one\n    |\"two\n    , x,\n)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "|\"one\n    |\"two" },
        { depth = 3, kind = ._Literal_String, text = "|\"one\n    |\"two" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // in a block inside a list, an operator line continues the line before it, as anywhere else
    expect_expression(t, "f(@block {\n    x := a\n        + b\n    @give x\n})", {
        { depth = 0, kind = ._File, text = "f(@block {\n    x := a\n        + b\n    @give x\n})" },
        { depth = 1, kind = ._Call, text = "f(@block {\n    x := a\n        + b\n    @give x\n})" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@block {\n    x := a\n        + b\n    @give x\n}" },
        { depth = 3, kind = ._Block, text = "@block {\n    x := a\n        + b\n    @give x\n}" },
        { depth = 4, kind = ._Declaration, text = "x := a\n        + b" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Operation_Binary_Arithmetic, text = "a\n        + b" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 4, kind = ._Give, text = "@give x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
    })

    // and so does a condition's `@do` on the next line
    expect_expression(t, "f(@if a\n    @do { 1 })", {
        { depth = 0, kind = ._File, text = "f(@if a\n    @do { 1 })" },
        { depth = 1, kind = ._Call, text = "f(@if a\n    @do { 1 })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@if a\n    @do { 1 }" },
        { depth = 3, kind = ._If, text = "@if a\n    @do { 1 }" },
        { depth = 4, kind = ._Branch_If, text = "@if a\n    @do { 1 }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Body, text = "@do { 1 }" },
        { depth = 6, kind = ._Literal_Number, text = "1" },
    })

    // inside a group, newlines mean nothing at all, blank lines included
    expect_expression(t, "(a +\n\n    b)", {
        { depth = 0, kind = ._File, text = "(a +\n\n    b)" },
        { depth = 1, kind = ._Group, text = "(a +\n\n    b)" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a +\n\n    b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })

    // and a list inside a group keeps its own rule
    expect_expression(t, "(f(a,\n    b) + c)", {
        { depth = 0, kind = ._File, text = "(f(a,\n    b) + c)" },
        { depth = 1, kind = ._Group, text = "(f(a,\n    b) + c)" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "f(a,\n    b) + c" },
        { depth = 3, kind = ._Call, text = "f(a,\n    b)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Argument, text = "b" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })
}
