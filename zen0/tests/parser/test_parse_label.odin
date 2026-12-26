package zen0__tests__parser

import "core:testing"

@(test)
test_parse_label :: proc(t: ^testing.T) {
    // a label is the first child of the block it names
    expect_expression(t, "$_search @do { a }", {
        { depth = 0, kind = ._File, text = "$_search @do { a }" },
        { depth = 1, kind = ._Block, text = "$_search @do { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_search" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    // as a whole line of a block
    expect_expression(t, "@do {\n    x := 1\n    $_l @do { a }\n    b\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    x := 1\n    $_l @do { a }\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    x := 1\n    $_l @do { a }\n    b\n}" },
        { depth = 2, kind = ._Declaration, text = "x := 1" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Block, text = "$_l @do { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_file(t, "x :: $_l @do { @give $_l 1 }", {
        { depth = 0, kind = ._File, text = "x :: $_l @do { @give $_l 1 }" },
        { depth = 1, kind = ._Declaration, text = "x :: $_l @do { @give $_l 1 }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Block, text = "$_l @do { @give $_l 1 }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Give, text = "@give $_l 1" },
        { depth = 4, kind = ._Label_Referenced, text = "$_l" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    // newlines between a label and its `@do` mean nothing (comment lines included)
    expect_expression(t, "$_l\n@do { a }", {
        { depth = 0, kind = ._File, text = "$_l\n@do { a }" },
        { depth = 1, kind = ._Block, text = "$_l\n@do { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "$_l\n|- note\n@do { a }", {
        { depth = 0, kind = ._File, text = "$_l\n|- note\n@do { a }" },
        { depth = 1, kind = ._Block, text = "$_l\n|- note\n@do { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    // a label anywhere a block is (an argument, an item, the value of a construction)
    expect_expression(t, "f($_l @do { a })", {
        { depth = 0, kind = ._File, text = "f($_l @do { a })" },
        { depth = 1, kind = ._Call, text = "f($_l @do { a })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "$_l @do { a }" },
        { depth = 3, kind = ._Block, text = "$_l @do { a }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "{ $_l @do { a } }", {
        { depth = 0, kind = ._File, text = "{ $_l @do { a } }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ $_l @do { a } }" },
        { depth = 2, kind = ._Unsettled_BraceItem, text = "$_l @do { a }" },
        { depth = 3, kind = ._Block, text = "$_l @do { a }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "T $_l @do { a }", {
        { depth = 0, kind = ._File, text = "T $_l @do { a }" },
        { depth = 1, kind = ._Construction, text = "T $_l @do { a }" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Block, text = "$_l @do { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // on the block of any branch of an `@if` (a label in a condition always begins its block)
    expect_expression(t, "@if c @do { a } @elif d $_m @do { b } @else $_n @do { c }", {
        { depth = 0, kind = ._File, text = "@if c @do { a } @elif d $_m @do { b } @else $_n @do { c }" },
        { depth = 1, kind = ._If, text = "@if c @do { a } @elif d $_m @do { b } @else $_n @do { c }" },
        { depth = 2, kind = ._IfBranch, text = "@if c @do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Block, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._IfBranch, text = "@elif d $_m @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "d" },
        { depth = 3, kind = ._Block, text = "$_m @do { b }" },
        { depth = 4, kind = ._Label_Declared, text = "$_m" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._IfBranch, text = "@else $_n @do { c }" },
        { depth = 3, kind = ._Block, text = "$_n @do { c }" },
        { depth = 4, kind = ._Label_Declared, text = "$_n" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@if T $_l @do { a }", {
        { depth = 0, kind = ._File, text = "@if T $_l @do { a }" },
        { depth = 1, kind = ._If, text = "@if T $_l @do { a }" },
        { depth = 2, kind = ._IfBranch, text = "@if T $_l @do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Block, text = "$_l @do { a }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // the newlines between a condition, a label and its `@do` mean nothing
    expect_expression(t, "@do {\n    @if c\n        $_l\n        @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    @if c\n        $_l\n        @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    @if c\n        $_l\n        @do { a }\n}" },
        { depth = 2, kind = ._If, text = "@if c\n        $_l\n        @do { a }" },
        { depth = 3, kind = ._IfBranch, text = "@if c\n        $_l\n        @do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 4, kind = ._Block, text = "$_l\n        @do { a }" },
        { depth = 5, kind = ._Label_Declared, text = "$_l" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
    })

    // a group ignores every newline, blank lines included
    expect_expression(t, "($_l\n\n@do { a })", {
        { depth = 0, kind = ._File, text = "($_l\n\n@do { a })" },
        { depth = 1, kind = ._Group, text = "($_l\n\n@do { a })" },
        { depth = 2, kind = ._Block, text = "$_l\n\n@do { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })
}
