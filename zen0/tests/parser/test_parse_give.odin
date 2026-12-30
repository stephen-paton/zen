package zen0__tests__parser

import "core:testing"

@(test)
test_parse_give :: proc(t: ^testing.T) {
    expect_expression(t, "@block { @give a }", {
        { depth = 0, kind = ._File, text = "@block { @give a }" },
        { depth = 1, kind = ._Block, text = "@block { @give a }" },
        { depth = 2, kind = ._Give, text = "@give a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a give is a whole line, after any other lines
    expect_expression(t, "@block {\n    sub := sum(items)\n    @give sub - discount\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    sub := sum(items)\n    @give sub - discount\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    sub := sum(items)\n    @give sub - discount\n}" },
        { depth = 2, kind = ._Declaration, text = "sub := sum(items)" },
        { depth = 3, kind = ._Name_Declared, text = "sub" },
        { depth = 3, kind = ._Call, text = "sum(items)" },
        { depth = 4, kind = ._Name_Referenced, text = "sum" },
        { depth = 4, kind = ._Argument, text = "items" },
        { depth = 5, kind = ._Name_Referenced, text = "items" },
        { depth = 2, kind = ._Give, text = "@give sub - discount" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "sub - discount" },
        { depth = 4, kind = ._Name_Referenced, text = "sub" },
        { depth = 4, kind = ._Name_Referenced, text = "discount" },
    })

    // `@give` starts its line, so a negative value doesn't join the line before
    expect_expression(t, "@block {\n    log(a)\n    @give -1\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    log(a)\n    @give -1\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    log(a)\n    @give -1\n}" },
        { depth = 2, kind = ._Call, text = "log(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "log" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Give, text = "@give -1" },
        { depth = 3, kind = ._Operation_Prefix_Arithmetic, text = "-1" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    // the value continues onto a line starting with a binary operator
    expect_expression(t, "@block {\n    @give total\n        + tax\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @give total\n        + tax\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @give total\n        + tax\n}" },
        { depth = 2, kind = ._Give, text = "@give total\n        + tax" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "total\n        + tax" },
        { depth = 4, kind = ._Name_Referenced, text = "total" },
        { depth = 4, kind = ._Name_Referenced, text = "tax" },
    })

    // a give's value may itself be a block, so blocks nest
    expect_expression(t, "@block { @give @block { @give a } }", {
        { depth = 0, kind = ._File, text = "@block { @give @block { @give a } }" },
        { depth = 1, kind = ._Block, text = "@block { @give @block { @give a } }" },
        { depth = 2, kind = ._Give, text = "@give @block { @give a }" },
        { depth = 3, kind = ._Block, text = "@block { @give a }" },
        { depth = 4, kind = ._Give, text = "@give a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
    })

    // inside the bodies of an `@if`
    expect_expression(t, "@if c @do { @give a } @else @do { @give b }", {
        { depth = 0, kind = ._File, text = "@if c @do { @give a } @else @do { @give b }" },
        { depth = 1, kind = ._If, text = "@if c @do { @give a } @else @do { @give b }" },
        { depth = 2, kind = ._Branch_If, text = "@if c @do { @give a }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { @give a }" },
        { depth = 4, kind = ._Give, text = "@give a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Branch_If, text = "@else @do { @give b }" },
        { depth = 3, kind = ._Body, text = "@do { @give b }" },
        { depth = 4, kind = ._Give, text = "@give b" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
    })

    // lines after a give still parse (rejecting them as unreachable is the checker's job)
    expect_expression(t, "@block {\n    @give a\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @give a\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @give a\n    b\n}" },
        { depth = 2, kind = ._Give, text = "@give a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // a label after `@give` names the block to leave
    expect_expression(t, "@block { @give $_l a }", {
        { depth = 0, kind = ._File, text = "@block { @give $_l a }" },
        { depth = 1, kind = ._Block, text = "@block { @give $_l a }" },
        { depth = 2, kind = ._Give, text = "@give $_l a" },
        { depth = 3, kind = ._Label_Referenced, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a label directly after `@give` is always the block to leave, so a labelled block as the value needs another label
    // (or a group) before it
    expect_expression(t, "@block { @give $_a @block { @give b } }", {
        { depth = 0, kind = ._File, text = "@block { @give $_a @block { @give b } }" },
        { depth = 1, kind = ._Block, text = "@block { @give $_a @block { @give b } }" },
        { depth = 2, kind = ._Give, text = "@give $_a @block { @give b }" },
        { depth = 3, kind = ._Label_Referenced, text = "$_a" },
        { depth = 3, kind = ._Block, text = "@block { @give b }" },
        { depth = 4, kind = ._Give, text = "@give b" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@block { @give $_a $_b @block { @give c } }", {
        { depth = 0, kind = ._File, text = "@block { @give $_a $_b @block { @give c } }" },
        { depth = 1, kind = ._Block, text = "@block { @give $_a $_b @block { @give c } }" },
        { depth = 2, kind = ._Give, text = "@give $_a $_b @block { @give c }" },
        { depth = 3, kind = ._Label_Referenced, text = "$_a" },
        { depth = 3, kind = ._Block, text = "$_b @block { @give c }" },
        { depth = 4, kind = ._Label_Declared, text = "$_b" },
        { depth = 4, kind = ._Give, text = "@give c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@block { @give ($_b @block { @give c }) }", {
        { depth = 0, kind = ._File, text = "@block { @give ($_b @block { @give c }) }" },
        { depth = 1, kind = ._Block, text = "@block { @give ($_b @block { @give c }) }" },
        { depth = 2, kind = ._Give, text = "@give ($_b @block { @give c })" },
        { depth = 3, kind = ._Group, text = "($_b @block { @give c })" },
        { depth = 4, kind = ._Block, text = "$_b @block { @give c }" },
        { depth = 5, kind = ._Label_Declared, text = "$_b" },
        { depth = 5, kind = ._Give, text = "@give c" },
        { depth = 6, kind = ._Name_Referenced, text = "c" },
    })
}
