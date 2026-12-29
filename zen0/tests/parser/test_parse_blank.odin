package zen0__tests__parser

import "core:testing"

@(test)
test_parse_blank :: proc(t: ^testing.T) {
    // a bare `_` as the whole target of an assignment is a discard
    expect_expression(t, "@block { _ = a }", {
        { depth = 0, kind = ._File, text = "@block { _ = a }" },
        { depth = 1, kind = ._Block, text = "@block { _ = a }" },
        { depth = 2, kind = ._Assignment, text = "_ = a" },
        { depth = 3, kind = ._Discard, text = "_" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a bare `_` as the whole type of a declaration is inferred
    expect_file(t, "x : _ : _", {
        { depth = 0, kind = ._File, text = "x : _ : _" },
        { depth = 1, kind = ._Declaration, text = "x : _ : _" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "_" },
        { depth = 3, kind = ._Infer, text = "_" },
        { depth = 2, kind = ._Unsettled_Blank, text = "_" },
    })

    // only a whole target or a whole type is settled
    expect_expression(t, "@block { _.a = b }", {
        { depth = 0, kind = ._File, text = "@block { _.a = b }" },
        { depth = 1, kind = ._Block, text = "@block { _.a = b }" },
        { depth = 2, kind = ._Assignment, text = "_.a = b" },
        { depth = 3, kind = ._MemberAccess, text = "_.a" },
        { depth = 4, kind = ._Unsettled_Blank, text = "_" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })

    expect_file(t, "x : _.T = a", {
        { depth = 0, kind = ._File, text = "x : _.T = a" },
        { depth = 1, kind = ._Declaration, text = "x : _.T = a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "_.T" },
        { depth = 3, kind = ._MemberAccess, text = "_.T" },
        { depth = 4, kind = ._Unsettled_Blank, text = "_" },
        { depth = 4, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    // anywhere else, a bare `_` stays unsettled
    expect_expression(t, "@block {\n    _\n    a = _\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    _\n    a = _\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    _\n    a = _\n}" },
        { depth = 2, kind = ._Unsettled_Blank, text = "_" },
        { depth = 2, kind = ._Assignment, text = "a = _" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Unsettled_Blank, text = "_" },
    })

    expect_expression(t, "{ _, _a }", {
        { depth = 0, kind = ._File, text = "{ _, _a }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ _, _a }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_" },
        { depth = 3, kind = ._Unsettled_Blank, text = "_" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 3, kind = ._Name_Referenced, text = "_a" },
    })
}
