package zen0__tests__parser

import "core:testing"

@(test)
test_parse_line_continuation :: proc(t: ^testing.T) {
    // a line that starts with `.` continues the line before it
    expect_expression(t, "value\n    .field", {
        { depth = 0, kind = ._File, text = "value\n    .field" },
        { depth = 1, kind = ._MemberAccess, text = "value\n    .field" },
        { depth = 2, kind = ._Name_Referenced, text = "value" },
        { depth = 2, kind = ._Name_Referenced, text = "field" },
    })

    expect_expression(t, "name.trim()\n    .lower()\n    .split(\",\")", {
        { depth = 0, kind = ._File, text = "name.trim()\n    .lower()\n    .split(\",\")" },
        { depth = 1, kind = ._Call, text = "name.trim()\n    .lower()\n    .split(\",\")" },
        { depth = 2, kind = ._MemberAccess, text = "name.trim()\n    .lower()\n    .split" },
        { depth = 3, kind = ._Call, text = "name.trim()\n    .lower()" },
        { depth = 4, kind = ._MemberAccess, text = "name.trim()\n    .lower" },
        { depth = 5, kind = ._Call, text = "name.trim()" },
        { depth = 6, kind = ._MemberAccess, text = "name.trim" },
        { depth = 7, kind = ._Name_Referenced, text = "name" },
        { depth = 7, kind = ._Name_Referenced, text = "trim" },
        { depth = 5, kind = ._Name_Referenced, text = "lower" },
        { depth = 3, kind = ._Name_Referenced, text = "split" },
        { depth = 2, kind = ._Argument, text = "\",\"" },
        { depth = 3, kind = ._Literal_String, text = "\",\"" },
    })

    // anything else starts a line of its own, so a construction can't run across lines
    expect_expression(t, "U8\n    x", {
        { depth = 0, kind = ._File, text = "U8\n    x" },
        { depth = 1, kind = ._Name_Referenced, text = "U8" },
    })

    // newlines between a condition and its `@do` mean nothing
    expect_expression(t, "@if count > 0\n    @and ready\n    @do {\n    go()\n}", {
        { depth = 0, kind = ._File, text = "@if count > 0\n    @and ready\n    @do {\n    go()\n}" },
        { depth = 1, kind = ._If, text = "@if count > 0\n    @and ready\n    @do {\n    go()\n}" },
        { depth = 2, kind = ._IfBranch, text = "@if count > 0\n    @and ready\n    @do {\n    go()\n}" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "count > 0\n    @and ready" },
        { depth = 4, kind = ._Operation_Binary_Comparison, text = "count > 0" },
        { depth = 5, kind = ._Name_Referenced, text = "count" },
        { depth = 5, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Name_Referenced, text = "ready" },
        { depth = 3, kind = ._Block, text = "@do {\n    go()\n}" },
        { depth = 4, kind = ._Call, text = "go()" },
        { depth = 5, kind = ._Name_Referenced, text = "go" },
    })

    expect_expression(t, "@if a\n\n    @do { go() }", {
        { depth = 0, kind = ._File, text = "@if a\n\n    @do { go() }" },
        { depth = 1, kind = ._If, text = "@if a\n\n    @do { go() }" },
        { depth = 2, kind = ._IfBranch, text = "@if a\n\n    @do { go() }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Block, text = "@do { go() }" },
        { depth = 4, kind = ._Call, text = "go()" },
        { depth = 5, kind = ._Name_Referenced, text = "go" },
    })

    expect_expression(t, "@if a @do { x }\n@elif b\n    @do { y }", {
        { depth = 0, kind = ._File, text = "@if a @do { x }\n@elif b\n    @do { y }" },
        { depth = 1, kind = ._If, text = "@if a @do { x }\n@elif b\n    @do { y }" },
        { depth = 2, kind = ._IfBranch, text = "@if a @do { x }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Block, text = "@do { x }" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._IfBranch, text = "@elif b\n    @do { y }" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Block, text = "@do { y }" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
    })

    // but an `@else` has no condition, so its `@do` must follow it on the same line
    expect_expression(t, "@if a @do { x } @else\n    @do { y }", {
        { depth = 0, kind = ._File, text = "@if a @do { x } @else\n    @do { y }" },
        { depth = 1, kind = ._If, text = "@if a @do { x } @else" },
        { depth = 2, kind = ._IfBranch, text = "@if a @do { x }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Block, text = "@do { x }" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._IfBranch, text = "@else" },
    }, { { message = "expected `@do`, found a newline", at = "\n" } })
}
