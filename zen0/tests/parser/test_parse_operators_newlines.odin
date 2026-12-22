package zen0__tests__parser

import "core:testing"

@(test)
test_parse_operators_newlines :: proc(t: ^testing.T) {
    // a newline ends the expression
    expect_expression(t, "a\n+ b", {
        { depth = 0, kind = ._File, text = "a\n+ b" },
        { depth = 1, kind = ._Name_Referenced, text = "a" },
    })

    // so a line can't end in a binary operator
    expect_expression(t, "@do {\n    price +\n    tax\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    price +\n    tax\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    price +\n    tax\n}" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "price +" },
        { depth = 3, kind = ._Name_Referenced, text = "price" },
        { depth = 2, kind = ._Name_Referenced, text = "tax" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // and a line starting with `-` is a line of its own
    expect_expression(t, "@do {\n    total = price\n    - discount\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    total = price\n    - discount\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    total = price\n    - discount\n}" },
        { depth = 2, kind = ._Assignment, text = "total = price" },
        { depth = 3, kind = ._Name_Referenced, text = "total" },
        { depth = 3, kind = ._Name_Referenced, text = "price" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "- discount" },
        { depth = 3, kind = ._Name_Referenced, text = "discount" },
    })

    // but a continuation does not end it
    expect_expression(t, "@do {\n    total = price\n    |: + tax\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    total = price\n    |: + tax\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    total = price\n    |: + tax\n}" },
        { depth = 2, kind = ._Assignment, text = "total = price\n    |: + tax" },
        { depth = 3, kind = ._Name_Referenced, text = "total" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "price\n    |: + tax" },
        { depth = 4, kind = ._Name_Referenced, text = "price" },
        { depth = 4, kind = ._Name_Referenced, text = "tax" },
    })

    // inside `( )` or a brace literal, newlines mean nothing
    expect_expression(t, "(price\n    + tax)", {
        { depth = 0, kind = ._File, text = "(price\n    + tax)" },
        { depth = 1, kind = ._Group, text = "(price\n    + tax)" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "price\n    + tax" },
        { depth = 3, kind = ._Name_Referenced, text = "price" },
        { depth = 3, kind = ._Name_Referenced, text = "tax" },
    })

    expect_expression(t, "measure(width *\n    height, units)", {
        { depth = 0, kind = ._File, text = "measure(width *\n    height, units)" },
        { depth = 1, kind = ._Call, text = "measure(width *\n    height, units)" },
        { depth = 2, kind = ._Name_Referenced, text = "measure" },
        { depth = 2, kind = ._Argument, text = "width *\n    height" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "width *\n    height" },
        { depth = 4, kind = ._Name_Referenced, text = "width" },
        { depth = 4, kind = ._Name_Referenced, text = "height" },
        { depth = 2, kind = ._Argument, text = "units" },
        { depth = 3, kind = ._Name_Referenced, text = "units" },
    })

    expect_expression(t, "{ a\n    - b, c }", {
        { depth = 0, kind = ._File, text = "{ a\n    - b, c }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a\n    - b, c }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "a\n    - b" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "a\n    - b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "c" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    // so a continuation there changes nothing
    expect_expression(t, "(a\n|: + b)", {
        { depth = 0, kind = ._File, text = "(a\n|: + b)" },
        { depth = 1, kind = ._Group, text = "(a\n|: + b)" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "a\n|: + b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })

    // unless a block is nearer, where newlines end lines again
    expect_expression(t, "(@do {\n    step()\n    - x\n})", {
        { depth = 0, kind = ._File, text = "(@do {\n    step()\n    - x\n})" },
        { depth = 1, kind = ._Group, text = "(@do {\n    step()\n    - x\n})" },
        { depth = 2, kind = ._Block, text = "@do {\n    step()\n    - x\n}" },
        { depth = 3, kind = ._Call, text = "step()" },
        { depth = 4, kind = ._Name_Referenced, text = "step" },
        { depth = 3, kind = ._Operation_Prefix_Arithmetic, text = "- x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    })
}
