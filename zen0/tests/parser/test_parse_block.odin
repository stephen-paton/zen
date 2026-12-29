package zen0__tests__parser

import "core:testing"

@(test)
test_parse_block :: proc(t: ^testing.T) {
    expect_expression(t, "@block {}", {
        { depth = 0, kind = ._File, text = "@block {}" },
        { depth = 1, kind = ._Block, text = "@block {}" },
    })

    expect_expression(t, "@block { a }", {
        { depth = 0, kind = ._File, text = "@block { a }" },
        { depth = 1, kind = ._Block, text = "@block { a }" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    // lines are separated by newlines, and blank lines mean nothing
    expect_expression(t, "@block {\n\n    a\n\n    b\n\n}", {
        { depth = 0, kind = ._File, text = "@block {\n\n    a\n\n    b\n\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n\n    a\n\n    b\n\n}" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // every kind of line
    expect_expression(t, "@block {\n    x :: a\n    @mut y : U8 = b\n    y = c\n    _ = d\n    y\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x :: a\n    @mut y : U8 = b\n    y = c\n    _ = d\n    y\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x :: a\n    @mut y : U8 = b\n    y = c\n    _ = d\n    y\n}" },
        { depth = 2, kind = ._Declaration, text = "x :: a" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Declaration, text = "@mut y : U8 = b" },
        { depth = 3, kind = ._Name_Declared, text = "y" },
        { depth = 3, kind = ._TypeAnnotation, text = "U8" },
        { depth = 4, kind = ._Name_Referenced, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Assignment, text = "y = c" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Assignment, text = "_ = d" },
        { depth = 3, kind = ._Discard, text = "_" },
        { depth = 3, kind = ._Name_Referenced, text = "d" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // an assignment's target is any expression (whether it can be assigned to is decided later)
    expect_expression(t, "@block { a.b = c }", {
        { depth = 0, kind = ._File, text = "@block { a.b = c }" },
        { depth = 1, kind = ._Block, text = "@block { a.b = c }" },
        { depth = 2, kind = ._Assignment, text = "a.b = c" },
        { depth = 3, kind = ._MemberAccess, text = "a.b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    // a block is a value, so blocks nest
    expect_expression(t, "@block { @block { a } }", {
        { depth = 0, kind = ._File, text = "@block { @block { a } }" },
        { depth = 1, kind = ._Block, text = "@block { @block { a } }" },
        { depth = 2, kind = ._Block, text = "@block { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a block after a type is a construction (the procedure form)
    expect_expression(t, "@.Proc @block {\n    a\n}", {
        { depth = 0, kind = ._File, text = "@.Proc @block {\n    a\n}" },
        { depth = 1, kind = ._Construction, text = "@.Proc @block {\n    a\n}" },
        { depth = 2, kind = ._MemberAccess, text = "@.Proc" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Proc" },
        { depth = 2, kind = ._Block, text = "@block {\n    a\n}" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // newlines inside a brace literal do not end the line
    expect_expression(t, "@block {\n    x :: {\n        _a,\n    }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x :: {\n        _a,\n    }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x :: {\n        _a,\n    }\n}" },
        { depth = 2, kind = ._Declaration, text = "x :: {\n        _a,\n    }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Literal_Brace, text = "{\n        _a,\n    }" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 5, kind = ._Name_Referenced, text = "_a" },
    })
}
