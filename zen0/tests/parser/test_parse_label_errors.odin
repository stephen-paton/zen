package zen0__tests__parser

import "core:testing"

@(test)
test_parse_label_errors :: proc(t: ^testing.T) {
    // a label must be followed by its block
    expect_expression(t, "$_l", {
        { depth = 0, kind = ._File, text = "$_l" },
        { depth = 1, kind = ._Block, text = "$_l" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
    }, { { message = "expected `@do`, found the end of the file", at = "" } })

    expect_expression(t, "$_l a", {
        { depth = 0, kind = ._File, text = "$_l a" },
        { depth = 1, kind = ._Construction, text = "$_l a" },
        { depth = 2, kind = ._Block, text = "$_l" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found `a`", at = "a" } })

    // a blank line ends the label's line
    expect_expression(t, "@do {\n    $_l\n\n    @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@do {\n    $_l\n\n    @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@do {\n    $_l\n\n    @do { a }\n}" },
        { depth = 2, kind = ._Block, text = "$_l" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Block, text = "@do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found a newline", at = "\n" } })

    expect_expression(t, "@if c\n\n$_l @do { a }", {
        { depth = 0, kind = ._File, text = "@if c\n\n$_l @do { a }" },
        { depth = 1, kind = ._If, text = "@if c" },
        { depth = 2, kind = ._IfBranch, text = "@if c" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do` or a label, found a newline", at = "\n" } })

    // recovery stops at a label, so the block keeps it
    expect_expression(t, "@if a b $_l @do { c }", {
        { depth = 0, kind = ._File, text = "@if a b $_l @do { c }" },
        { depth = 1, kind = ._If, text = "@if a b $_l @do { c }" },
        { depth = 2, kind = ._IfBranch, text = "@if a b $_l @do { c }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Error, text = "b" },
        { depth = 3, kind = ._Block, text = "$_l @do { c }" },
        { depth = 4, kind = ._Label_Declared, text = "$_l" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do` or a label, found `b`", at = "b" } })

    // only declarations are allowed at the top level
    expect_file(t, "$_l @do { a }\nx :: b", {
        { depth = 0, kind = ._File, text = "$_l @do { a }\nx :: b" },
        { depth = 1, kind = ._Error, text = "$_l @do { a }" },
        { depth = 1, kind = ._Declaration, text = "x :: b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected a declaration, found `$_l`", at = "$_l" } })
}
