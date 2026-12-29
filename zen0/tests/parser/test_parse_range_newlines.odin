package zen0__tests__parser

import "core:testing"

@(test)
test_parse_range_newlines :: proc(t: ^testing.T) {
    // a line that starts with a range operator continues the line before it
    expect_expression(t, "@block {\n    span := first\n        ..<last\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    span := first\n        ..<last\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    span := first\n        ..<last\n}" },
        { depth = 2, kind = ._Declaration, text = "span := first\n        ..<last" },
        { depth = 3, kind = ._Name_Declared, text = "span" },
        { depth = 3, kind = ._Range, text = "first\n        ..<last" },
        { depth = 4, kind = ._Name_Referenced, text = "first" },
        { depth = 4, kind = ._Name_Referenced, text = "last" },
    })

    expect_expression(t, "@block {\n    span := first\n        ..=last\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    span := first\n        ..=last\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    span := first\n        ..=last\n}" },
        { depth = 2, kind = ._Declaration, text = "span := first\n        ..=last" },
        { depth = 3, kind = ._Name_Declared, text = "span" },
        { depth = 3, kind = ._Range, text = "first\n        ..=last" },
        { depth = 4, kind = ._Name_Referenced, text = "first" },
        { depth = 4, kind = ._Name_Referenced, text = "last" },
    })

    expect_expression(t, "@block {\n    tail := start\n        ..\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    tail := start\n        ..\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    tail := start\n        ..\n}" },
        { depth = 2, kind = ._Declaration, text = "tail := start\n        .." },
        { depth = 3, kind = ._Name_Declared, text = "tail" },
        { depth = 3, kind = ._Range, text = "start\n        .." },
        { depth = 4, kind = ._Name_Referenced, text = "start" },
    })

    // a line can end in `..`, which takes no end
    expect_expression(t, "@block {\n    tail := start..\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    tail := start..\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    tail := start..\n    b\n}" },
        { depth = 2, kind = ._Declaration, text = "tail := start.." },
        { depth = 3, kind = ._Name_Declared, text = "tail" },
        { depth = 3, kind = ._Range, text = "start.." },
        { depth = 4, kind = ._Name_Referenced, text = "start" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // but not in `..<` or `..=`, which do
    expect_expression(t, "@block {\n    span := first..<\n        last\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    span := first..<\n        last\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    span := first..<\n        last\n}" },
        { depth = 2, kind = ._Declaration, text = "span := first..<" },
        { depth = 3, kind = ._Name_Declared, text = "span" },
        { depth = 3, kind = ._Range, text = "first..<" },
        { depth = 4, kind = ._Name_Referenced, text = "first" },
        { depth = 2, kind = ._Name_Referenced, text = "last" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // a blank line stops the continuation, so the range operator line starts a line of its own (an unused value, which
    // is left to the checker)
    expect_expression(t, "@block {\n    span := first\n\n    ..<last\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    span := first\n\n    ..<last\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    span := first\n\n    ..<last\n}" },
        { depth = 2, kind = ._Declaration, text = "span := first" },
        { depth = 3, kind = ._Name_Declared, text = "span" },
        { depth = 3, kind = ._Name_Referenced, text = "first" },
        { depth = 2, kind = ._Range, text = "..<last" },
        { depth = 3, kind = ._Name_Referenced, text = "last" },
    })

    // in a list, a list item ends with its line
    expect_expression(t, "f(first\n    ..<last)", {
        { depth = 0, kind = ._File, text = "f(first\n    ..<last)" },
        { depth = 1, kind = ._Call, text = "f(first\n    ..<last)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "first" },
        { depth = 3, kind = ._Name_Referenced, text = "first" },
        { depth = 2, kind = ._Error, text = "..<last" },
    }, { { message = "expected `,` or `)`, found `..<`", at = "..<" } })

    // and a group lets a range run across lines
    expect_expression(t, "f((first\n    ..<last))", {
        { depth = 0, kind = ._File, text = "f((first\n    ..<last))" },
        { depth = 1, kind = ._Call, text = "f((first\n    ..<last))" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(first\n    ..<last)" },
        { depth = 3, kind = ._Group, text = "(first\n    ..<last)" },
        { depth = 4, kind = ._Range, text = "first\n    ..<last" },
        { depth = 5, kind = ._Name_Referenced, text = "first" },
        { depth = 5, kind = ._Name_Referenced, text = "last" },
    })
}
