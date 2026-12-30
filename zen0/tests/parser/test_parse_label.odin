package zen0__tests__parser

import "core:testing"

@(test)
test_parse_label :: proc(t: ^testing.T) {
    // a label is the first child of the construct it names (a block, an `@if` chain or a loop)
    expect_expression(t, "$_search @block { a }", {
        { depth = 0, kind = ._File, text = "$_search @block { a }" },
        { depth = 1, kind = ._Block, text = "$_search @block { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_search" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    // one label names a whole `@if` chain, and a give from any arm can leave it
    expect_expression(t, "$_k @if a @do { @give $_k 1 } @else @do { @give 2 }", {
        { depth = 0, kind = ._File, text = "$_k @if a @do { @give $_k 1 } @else @do { @give 2 }" },
        { depth = 1, kind = ._If, text = "$_k @if a @do { @give $_k 1 } @else @do { @give 2 }" },
        { depth = 2, kind = ._Label_Declared, text = "$_k" },
        { depth = 2, kind = ._Branch_If, text = "@if a @do { @give $_k 1 }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { @give $_k 1 }" },
        { depth = 4, kind = ._Give, text = "@give $_k 1" },
        { depth = 5, kind = ._Label_Referenced, text = "$_k" },
        { depth = 5, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Branch_If, text = "@else @do { @give 2 }" },
        { depth = 3, kind = ._Body, text = "@do { @give 2 }" },
        { depth = 4, kind = ._Give, text = "@give 2" },
        { depth = 5, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "$_rows @loop @do { @loop @do { @break $_rows } }", {
        { depth = 0, kind = ._File, text = "$_rows @loop @do { @loop @do { @break $_rows } }" },
        { depth = 1, kind = ._Loop_Bare, text = "$_rows @loop @do { @loop @do { @break $_rows } }" },
        { depth = 2, kind = ._Label_Declared, text = "$_rows" },
        { depth = 2, kind = ._Body, text = "@do { @loop @do { @break $_rows } }" },
        { depth = 3, kind = ._Loop_Bare, text = "@loop @do { @break $_rows }" },
        { depth = 4, kind = ._Body, text = "@do { @break $_rows }" },
        { depth = 5, kind = ._Break, text = "@break $_rows" },
        { depth = 6, kind = ._Label_Referenced, text = "$_rows" },
    })

    // as a whole line of a block, and as the value of a declaration
    expect_expression(t, "@block {\n    x := 1\n    $_l @block { a }\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x := 1\n    $_l @block { a }\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x := 1\n    $_l @block { a }\n    b\n}" },
        { depth = 2, kind = ._Declaration, text = "x := 1" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Block, text = "$_l @block { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_file(t, "x :: $_l @block { @give $_l 1 }", {
        { depth = 0, kind = ._File, text = "x :: $_l @block { @give $_l 1 }" },
        { depth = 1, kind = ._Declaration, text = "x :: $_l @block { @give $_l 1 }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Block, text = "$_l @block { @give $_l 1 }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Give, text = "@give $_l 1" },
        { depth = 4, kind = ._Label_Referenced, text = "$_l" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    expect_file(t, "x :: $_k @if a @do { @give 1 } @else @do { @give 2 }", {
        { depth = 0, kind = ._File, text = "x :: $_k @if a @do { @give 1 } @else @do { @give 2 }" },
        { depth = 1, kind = ._Declaration, text = "x :: $_k @if a @do { @give 1 } @else @do { @give 2 }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._If, text = "$_k @if a @do { @give 1 } @else @do { @give 2 }" },
        { depth = 3, kind = ._Label_Declared, text = "$_k" },
        { depth = 3, kind = ._Branch_If, text = "@if a @do { @give 1 }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { @give 1 }" },
        { depth = 5, kind = ._Give, text = "@give 1" },
        { depth = 6, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Branch_If, text = "@else @do { @give 2 }" },
        { depth = 4, kind = ._Body, text = "@do { @give 2 }" },
        { depth = 5, kind = ._Give, text = "@give 2" },
        { depth = 6, kind = ._Literal_Number, text = "2" },
    })

    // newlines between a label and what it names mean nothing (comment lines included)
    expect_expression(t, "$_l\n@block { a }", {
        { depth = 0, kind = ._File, text = "$_l\n@block { a }" },
        { depth = 1, kind = ._Block, text = "$_l\n@block { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "$_l\n|- note\n@block { a }", {
        { depth = 0, kind = ._File, text = "$_l\n|- note\n@block { a }" },
        { depth = 1, kind = ._Block, text = "$_l\n|- note\n@block { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "$_k\n@if a @do { b }", {
        { depth = 0, kind = ._File, text = "$_k\n@if a @do { b }" },
        { depth = 1, kind = ._If, text = "$_k\n@if a @do { b }" },
        { depth = 2, kind = ._Label_Declared, text = "$_k" },
        { depth = 2, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "$_rows\n@loop @do { a }", {
        { depth = 0, kind = ._File, text = "$_rows\n@loop @do { a }" },
        { depth = 1, kind = ._Loop_Bare, text = "$_rows\n@loop @do { a }" },
        { depth = 2, kind = ._Label_Declared, text = "$_rows" },
        { depth = 2, kind = ._Body, text = "@do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // a labelled construct anywhere a value is (an argument, a list item, the value of a construction)
    expect_expression(t, "f($_l @block { a })", {
        { depth = 0, kind = ._File, text = "f($_l @block { a })" },
        { depth = 1, kind = ._Call, text = "f($_l @block { a })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "$_l @block { a }" },
        { depth = 3, kind = ._Block, text = "$_l @block { a }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "{ $_l @block { a } }", {
        { depth = 0, kind = ._File, text = "{ $_l @block { a } }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ $_l @block { a } }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "$_l @block { a }" },
        { depth = 3, kind = ._Block, text = "$_l @block { a }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "T $_l @block { a }", {
        { depth = 0, kind = ._File, text = "T $_l @block { a }" },
        { depth = 1, kind = ._Construction, text = "T $_l @block { a }" },
        { depth = 2, kind = ._Name_Referenced, text = "T" },
        { depth = 2, kind = ._Block, text = "$_l @block { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    // in a condition, a labelled block is an ordinary value (only `@do` begins the body)
    expect_expression(t, "@if T $_l @block { a } @do { b }", {
        { depth = 0, kind = ._File, text = "@if T $_l @block { a } @do { b }" },
        { depth = 1, kind = ._If, text = "@if T $_l @block { a } @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if T $_l @block { a } @do { b }" },
        { depth = 3, kind = ._Construction, text = "T $_l @block { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "T" },
        { depth = 4, kind = ._Block, text = "$_l @block { a }" },
        { depth = 5, kind = ._Label_Declared, text = "$_l" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // a group ignores every newline, blank lines included
    expect_expression(t, "($_l\n\n@block { a })", {
        { depth = 0, kind = ._File, text = "($_l\n\n@block { a })" },
        { depth = 1, kind = ._Group, text = "($_l\n\n@block { a })" },
        { depth = 2, kind = ._Block, text = "$_l\n\n@block { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })
}
