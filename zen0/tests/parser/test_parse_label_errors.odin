package zen0__tests__parser

import "core:testing"

@(test)
test_parse_label_errors :: proc(t: ^testing.T) {
    // a label must be followed by what it names
    expect_expression(t, "$_l", {
        { depth = 0, kind = ._File, text = "$_l" },
        { depth = 1, kind = ._Block, text = "$_l" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
    }, { { message = "expected `@do`, `@if`, `@loop` or `@while`, found the end of the file", at = "" } })

    expect_expression(t, "$_l a", {
        { depth = 0, kind = ._File, text = "$_l a" },
        { depth = 1, kind = ._Construction, text = "$_l a" },
        { depth = 2, kind = ._Block, text = "$_l" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, `@if`, `@loop` or `@while`, found `a`", at = "a" } })

    // a blank line ends the label's line
    expect_expression(t, "@do {\n    $_l\n\n    @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    $_l\n\n    @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    $_l\n\n    @do { a }\n}" },
        { depth = 2, kind = ._Block, text = "$_l" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Block, text = "@do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, `@if`, `@loop` or `@while`, found a newline", at = "\n" } })

    expect_expression(t, "$_rows\n\n@loop @do { a }", {
        { depth = 0, kind = ._File, text = "$_rows\n\n@loop @do { a }" },
        { depth = 1, kind = ._Block, text = "$_rows" },
        { depth = 2, kind = ._Label_Declared, text = "$_rows" },
    }, { { message = "expected `@do`, `@if`, `@loop` or `@while`, found a newline", at = "\n" } })

    // the arms of an `@if` take no label of their own (the label goes before the `@if`)
    expect_expression(t, "@if c $_l @do { a }", {
        { depth = 0, kind = ._File, text = "@if c $_l @do { a }" },
        { depth = 1, kind = ._If, text = "@if c $_l @do { a }" },
        { depth = 2, kind = ._IfBranch, text = "@if c $_l @do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Error, text = "$_l" },
        { depth = 3, kind = ._Block, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found `$_l`", at = "$_l" } })

    expect_expression(t, "@if a @do { b } @elif c $_m @do { d }", {
        { depth = 0, kind = ._File, text = "@if a @do { b } @elif c $_m @do { d }" },
        { depth = 1, kind = ._If, text = "@if a @do { b } @elif c $_m @do { d }" },
        { depth = 2, kind = ._IfBranch, text = "@if a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Block, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._IfBranch, text = "@elif c $_m @do { d }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Error, text = "$_m" },
        { depth = 3, kind = ._Block, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected `@do`, found `$_m`", at = "$_m" } })

    // nor does a loop's body
    expect_expression(t, "@loop $_l @do { a }", {
        { depth = 0, kind = ._File, text = "@loop $_l @do { a }" },
        { depth = 1, kind = ._Construction, text = "@loop $_l @do { a }" },
        { depth = 2, kind = ._Loop_Bare, text = "@loop" },
        { depth = 2, kind = ._Block, text = "$_l @do { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found `$_l`", at = "$_l" } })

    // only declarations are allowed at the top level
    expect_file(t, "$_l @do { a }\nx :: b", {
        { depth = 0, kind = ._File, text = "$_l @do { a }\nx :: b" },
        { depth = 1, kind = ._Error, text = "$_l @do { a }" },
        { depth = 1, kind = ._Declaration, text = "x :: b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected a declaration, found `$_l`", at = "$_l" } })
}
