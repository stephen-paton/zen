package zen0__tests__parser

import "core:testing"

@(test)
test_parse_file :: proc(t: ^testing.T) {
    expect_file(t, "", {
        { depth = 0, kind = ._File, text = "" },
    })

    expect_file(t, "\n\n", {
        { depth = 0, kind = ._File, text = "\n\n" },
    })

    // the milestone
    expect_file(t, "Color :: @.Enum { _red, _green }", {
        { depth = 0, kind = ._File, text = "Color :: @.Enum { _red, _green }" },
        { depth = 1, kind = ._Declaration, text = "Color :: @.Enum { _red, _green }" },
        { depth = 2, kind = ._Name_Declared, text = "Color" },
        { depth = 2, kind = ._Construction, text = "@.Enum { _red, _green }" },
        { depth = 3, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "Enum" },
        { depth = 3, kind = ._Literal_Brace, text = "{ _red, _green }" },
        { depth = 4, kind = ._Unsettled_BraceItem, text = "_red" },
        { depth = 5, kind = ._Name_Referenced, text = "_red" },
        { depth = 4, kind = ._Unsettled_BraceItem, text = "_green" },
        { depth = 5, kind = ._Name_Referenced, text = "_green" },
    })

    // a type, and the runtime form
    expect_file(t, "x : U8 = y", {
        { depth = 0, kind = ._File, text = "x : U8 = y" },
        { depth = 1, kind = ._Declaration, text = "x : U8 = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    expect_file(t, "x : U8 : y", {
        { depth = 0, kind = ._File, text = "x : U8 : y" },
        { depth = 1, kind = ._Declaration, text = "x : U8 : y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // a declaration without a value (whether that is allowed where it appears is decided after parsing)
    expect_file(t, "x : U8\ny :: z", {
        { depth = 0, kind = ._File, text = "x : U8\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x : U8" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    })

    expect_file(t, "@mut x : U8 = y", {
        { depth = 0, kind = ._File, text = "@mut x : U8 = y" },
        { depth = 1, kind = ._Declaration, text = "@mut x : U8 = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // `_` as the whole type slot means infer
    expect_file(t, "x : _ = y", {
        { depth = 0, kind = ._File, text = "x : _ = y" },
        { depth = 1, kind = ._Declaration, text = "x : _ = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "_" },
        { depth = 3, kind = ._Infer, text = "_" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    expect_file(t, "f :: @.Proc @do {\n    a\n}", {
        { depth = 0, kind = ._File, text = "f :: @.Proc @do {\n    a\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: @.Proc @do {\n    a\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Construction, text = "@.Proc @do {\n    a\n}" },
        { depth = 3, kind = ._MemberAccess, text = "@.Proc" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "Proc" },
        { depth = 3, kind = ._Block, text = "@do {\n    a\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // `:=` is two tokens, so spacing inside it means nothing
    expect_file(t, "x : = y", {
        { depth = 0, kind = ._File, text = "x : = y" },
        { depth = 1, kind = ._Declaration, text = "x : = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // a construction in the type slot stops at the second `:`
    expect_file(t, "x : A b : c", {
        { depth = 0, kind = ._File, text = "x : A b : c" },
        { depth = 1, kind = ._Declaration, text = "x : A b : c" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "A b" },
        { depth = 3, kind = ._Construction, text = "A b" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    // newlines separate declarations, and blank lines around them mean nothing
    expect_file(t, "\na :: b\n\n\nc :: d\n", {
        { depth = 0, kind = ._File, text = "\na :: b\n\n\nc :: d\n" },
        { depth = 1, kind = ._Declaration, text = "a :: b" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    })

    // newlines inside a brace literal do not end the declaration
    expect_file(t, "Color :: @.Enum {\n    _red,\n}\nx :: y", {
        { depth = 0, kind = ._File, text = "Color :: @.Enum {\n    _red,\n}\nx :: y" },
        { depth = 1, kind = ._Declaration, text = "Color :: @.Enum {\n    _red,\n}" },
        { depth = 2, kind = ._Name_Declared, text = "Color" },
        { depth = 2, kind = ._Construction, text = "@.Enum {\n    _red,\n}" },
        { depth = 3, kind = ._MemberAccess, text = "@.Enum" },
        { depth = 4, kind = ._Name_Referenced, text = "@" },
        { depth = 4, kind = ._Name_Referenced, text = "Enum" },
        { depth = 3, kind = ._Literal_Brace, text = "{\n    _red,\n}" },
        { depth = 4, kind = ._Unsettled_BraceItem, text = "_red" },
        { depth = 5, kind = ._Name_Referenced, text = "_red" },
        { depth = 1, kind = ._Declaration, text = "x :: y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
    })

    // `|:` continues a declaration onto the next line
    expect_file(t, "x :: A\n|: b", {
        { depth = 0, kind = ._File, text = "x :: A\n|: b" },
        { depth = 1, kind = ._Declaration, text = "x :: A\n|: b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Construction, text = "A\n|: b" },
        { depth = 3, kind = ._Name_Referenced, text = "A" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })
}
