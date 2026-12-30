package zen0__tests__parser

import "core:testing"

@(test)
test_parse_loop :: proc(t: ^testing.T) {
    expect_expression(t, "@loop @do { a }", {
        { depth = 0, kind = ._File, text = "@loop @do { a }" },
        { depth = 1, kind = ._Loop_Bare, text = "@loop @do { a }" },
        { depth = 2, kind = ._Body, text = "@do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a loop is a value, given by a `@give` in its body (whether it is used is the checker's business)
    expect_expression(t, "@block { x := @loop @do { @give 1 } }", {
        { depth = 0, kind = ._File, text = "@block { x := @loop @do { @give 1 } }" },
        { depth = 1, kind = ._Block, text = "@block { x := @loop @do { @give 1 } }" },
        { depth = 2, kind = ._Declaration, text = "x := @loop @do { @give 1 }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Loop_Bare, text = "@loop @do { @give 1 }" },
        { depth = 4, kind = ._Body, text = "@do { @give 1 }" },
        { depth = 5, kind = ._Give, text = "@give 1" },
        { depth = 6, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "f(@loop @do { @give 1 })", {
        { depth = 0, kind = ._File, text = "f(@loop @do { @give 1 })" },
        { depth = 1, kind = ._Call, text = "f(@loop @do { @give 1 })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@loop @do { @give 1 }" },
        { depth = 3, kind = ._Loop_Bare, text = "@loop @do { @give 1 }" },
        { depth = 4, kind = ._Body, text = "@do { @give 1 }" },
        { depth = 5, kind = ._Give, text = "@give 1" },
        { depth = 6, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "T @loop @do { a }", {
        { depth = 0, kind = ._File, text = "T @loop @do { a }" },
        { depth = 1, kind = ._Construction, text = "T @loop @do { a }" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Loop_Bare, text = "@loop @do { a }" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@if @loop @do { @give c } @do { b }", {
        { depth = 0, kind = ._File, text = "@if @loop @do { @give c } @do { b }" },
        { depth = 1, kind = ._If, text = "@if @loop @do { @give c } @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if @loop @do { @give c } @do { b }" },
        { depth = 3, kind = ._Loop_Bare, text = "@loop @do { @give c }" },
        { depth = 4, kind = ._Body, text = "@do { @give c }" },
        { depth = 5, kind = ._Give, text = "@give c" },
        { depth = 6, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // as a whole line of a block
    expect_expression(t, "@block { @loop @do { a }\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block { @loop @do { a }\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block { @loop @do { a }\n    b\n}" },
        { depth = 2, kind = ._Loop_Bare, text = "@loop @do { a }" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })
}
