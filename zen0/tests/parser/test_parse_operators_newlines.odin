package zen0__tests__parser

import "core:testing"

@(test)
test_parse_operators_newlines :: proc(t: ^testing.T) {
    // a line that starts with a binary operator continues the line before it
    expect_expression(t, "a\n+ b", {
        { depth = 0, kind = ._File, text = "a\n+ b" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "a\n+ b" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // `-` included, since it is also a binary operator
    expect_expression(t, "@block {\n    total = price\n    - discount\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    total = price\n    - discount\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    total = price\n    - discount\n}" },
        { depth = 2, kind = ._Assignment, text = "total = price\n    - discount" },
        { depth = 3, kind = ._Name_Referenced, text = "total" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "price\n    - discount" },
        { depth = 4, kind = ._Name_Referenced, text = "price" },
        { depth = 4, kind = ._Name_Referenced, text = "discount" },
    })

    expect_expression(t, "@block {\n    a := f()\n    - b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    a := f()\n    - b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    a := f()\n    - b\n}" },
        { depth = 2, kind = ._Declaration, text = "a := f()\n    - b" },
        { depth = 3, kind = ._Name_Declared, text = "a" },
        { depth = 3, kind = ._Unsettled_Operators, text = "f()\n    - b" },
        { depth = 4, kind = ._Call, text = "f()" },
        { depth = 5, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // but the first line of a block has no line before it
    expect_expression(t, "@block {\n    - x\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    - x\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    - x\n}" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "- x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    // a line that starts with `!` is a line of its own (`!` is never binary)
    expect_expression(t, "@block {\n    ready = done\n    !failed\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    ready = done\n    !failed\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    ready = done\n    !failed\n}" },
        { depth = 2, kind = ._Assignment, text = "ready = done" },
        { depth = 3, kind = ._Name_Referenced, text = "ready" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!failed" },
        { depth = 3, kind = ._Name_Referenced, text = "failed" },
    })

    // and the operator lines after it continue it
    expect_expression(t, "@block {\n    a := f()\n    !done\n    - b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    a := f()\n    !done\n    - b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    a := f()\n    !done\n    - b\n}" },
        { depth = 2, kind = ._Declaration, text = "a := f()" },
        { depth = 3, kind = ._Name_Declared, text = "a" },
        { depth = 3, kind = ._Call, text = "f()" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!done\n    - b" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "done\n    - b" },
        { depth = 4, kind = ._Name_Referenced, text = "done" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // a line can't end in a binary operator
    expect_expression(t, "@block {\n    price +\n    tax\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    price +\n    tax\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    price +\n    tax\n}" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "price +" },
        { depth = 3, kind = ._Name_Referenced, text = "price" },
        { depth = 2, kind = ._Name_Referenced, text = "tax" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // comparison and logic operators continue a line too
    expect_expression(t, "count\n    == limit", {
        { depth = 0, kind = ._File, text = "count\n    == limit" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "count\n    == limit" },
        { depth = 2, kind = ._Name_Referenced, text = "count" },
        { depth = 2, kind = ._Name_Referenced, text = "limit" },
    })

    expect_expression(t, "ready\n    @and !failed\n    @or forced", {
        { depth = 0, kind = ._File, text = "ready\n    @and !failed\n    @or forced" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "ready\n    @and !failed\n    @or forced" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "ready\n    @and !failed" },
        { depth = 3, kind = ._Name_Referenced, text = "ready" },
        { depth = 3, kind = ._Operation_Prefix_Logic, text = "!failed" },
        { depth = 4, kind = ._Name_Referenced, text = "failed" },
        { depth = 2, kind = ._Name_Referenced, text = "forced" },
    })

    // and a compound assignment
    expect_expression(t, "@block {\n    total\n        += delta\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    total\n        += delta\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    total\n        += delta\n}" },
        { depth = 2, kind = ._Assignment_Compound, text = "total\n        += delta" },
        { depth = 3, kind = ._Name_Referenced, text = "total" },
        { depth = 3, kind = ._Name_Referenced, text = "delta" },
    })

    // across comment lines
    expect_file(t, "total := base\n    |- members only\n    - discount", {
        { depth = 0, kind = ._File, text = "total := base\n    |- members only\n    - discount" },
        { depth = 1, kind = ._Declaration, text = "total := base\n    |- members only\n    - discount" },
        { depth = 2, kind = ._Name_Declared, text = "total" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "base\n    |- members only\n    - discount" },
        { depth = 3, kind = ._Name_Referenced, text = "base" },
        { depth = 3, kind = ._Name_Referenced, text = "discount" },
    })

    // but not across a blank line, so the operator line starts a line of its own
    expect_file(t, "total := base\n\n    - discount", {
        { depth = 0, kind = ._File, text = "total := base\n\n    - discount" },
        { depth = 1, kind = ._Declaration, text = "total := base" },
        { depth = 2, kind = ._Name_Declared, text = "total" },
        { depth = 2, kind = ._Name_Referenced, text = "base" },
        { depth = 1, kind = ._Error, text = "- discount" },
    }, { { message = "expected a declaration, found `-`", at = "-" } })

    // inside a group, newlines mean nothing
    expect_expression(t, "(price\n    + tax)", {
        { depth = 0, kind = ._File, text = "(price\n    + tax)" },
        { depth = 1, kind = ._Group, text = "(price\n    + tax)" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "price\n    + tax" },
        { depth = 3, kind = ._Name_Referenced, text = "price" },
        { depth = 3, kind = ._Name_Referenced, text = "tax" },
    })

    // but in a list (a call's arguments or a brace literal), a list item ends with its line, so neither an operator at
    // the end of a line nor one starting the next continues it
    expect_expression(t, "measure(width *\n    height, units)", {
        { depth = 0, kind = ._File, text = "measure(width *\n    height, units)" },
        { depth = 1, kind = ._Call, text = "measure(width *\n    height, units)" },
        { depth = 2, kind = ._Name_Referenced, text = "measure" },
        { depth = 2, kind = ._Argument, text = "width *" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "width *" },
        { depth = 4, kind = ._Name_Referenced, text = "width" },
        { depth = 2, kind = ._Error, text = "height" },
        { depth = 2, kind = ._Argument, text = "units" },
        { depth = 3, kind = ._Name_Referenced, text = "units" },
    }, { { message = "expected an expression, found a newline", at = "\n" }, { message = "expected `,` or `)`, found `height`", at = "height" } })

    // a group around a list item lets it run across lines
    expect_expression(t, "f((a\n    - b), c)", {
        { depth = 0, kind = ._File, text = "f((a\n    - b), c)" },
        { depth = 1, kind = ._Call, text = "f((a\n    - b), c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(a\n    - b)" },
        { depth = 3, kind = ._Group, text = "(a\n    - b)" },
        { depth = 4, kind = ._Operation_Binary_Arithmetic, text = "a\n    - b" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Argument, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "{ a\n    - b, c }", {
        { depth = 0, kind = ._File, text = "{ a\n    - b, c }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a\n    - b, c }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "- b" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `,` or `}`, found `-`", at = "-" } })

    // and in a block inside them, an operator line continues the line before it, as anywhere else
    expect_expression(t, "(@block {\n    step()\n    - x\n})", {
        { depth = 0, kind = ._File, text = "(@block {\n    step()\n    - x\n})" },
        { depth = 1, kind = ._Group, text = "(@block {\n    step()\n    - x\n})" },
        { depth = 2, kind = ._Block, text = "@block {\n    step()\n    - x\n}" },
        { depth = 3, kind = ._Unsettled_Operators, text = "step()\n    - x" },
        { depth = 4, kind = ._Call, text = "step()" },
        { depth = 5, kind = ._Name_Referenced, text = "step" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    })
}
