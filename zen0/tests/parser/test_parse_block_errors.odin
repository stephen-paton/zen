package zen0__tests__parser

import "core:testing"

@(test)
test_parse_block_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@block", {
        { depth = 0, kind = ._File, text = "@block" },
        { depth = 1, kind = ._Block, text = "@block" },
    }, { { message = "expected `{`, found the end of the file", at = "" } })

    expect_expression(t, "@block { a", {
        { depth = 0, kind = ._File, text = "@block { a" },
        { depth = 1, kind = ._Block, text = "@block { a" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `}`, found the end of the file", at = "" } })

    // one line per line, and the next line still parses
    expect_expression(t, "@block {\n    a b\n    c\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    a b\n    c\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    a b\n    c\n}" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected a newline, found `b`", at = "b" } })

    // recovery stops at the block's `}`
    expect_expression(t, "@block { a b }", {
        { depth = 0, kind = ._File, text = "@block { a b }" },
        { depth = 1, kind = ._Block, text = "@block { a b }" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { { message = "expected a newline, found `b`", at = "b" } })

    expect_expression(t, "@block { : a\n    b }", {
        { depth = 0, kind = ._File, text = "@block { : a\n    b }" },
        { depth = 1, kind = ._Block, text = "@block { : a\n    b }" },
        { depth = 2, kind = ._Error, text = ": a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected an expression, found `:`", at = ":" } })

    // a declaration's recovery also stops at the block's `}`
    expect_expression(t, "@block { x : }", {
        { depth = 0, kind = ._File, text = "@block { x : }" },
        { depth = 1, kind = ._Block, text = "@block { x : }" },
        { depth = 2, kind = ._Declaration, text = "x :" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
    }, { { message = "expected a type, `:` or `=`, found `}`", at = "}" } })

    expect_expression(t, "@block { a = }", {
        { depth = 0, kind = ._File, text = "@block { a = }" },
        { depth = 1, kind = ._Block, text = "@block { a = }" },
        { depth = 2, kind = ._Assignment, text = "a =" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `}`", at = "}" } })

    // assignment is a whole line, so it does not chain
    expect_expression(t, "@block { a = b = c }", {
        { depth = 0, kind = ._File, text = "@block { a = b = c }" },
        { depth = 1, kind = ._Block, text = "@block { a = b = c }" },
        { depth = 2, kind = ._Assignment, text = "a = b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Error, text = "= c" },
    }, { { message = "expected a newline, found `=`", at = "=" } })

    expect_expression(t, "@block { @mut : a }", {
        { depth = 0, kind = ._File, text = "@block { @mut : a }" },
        { depth = 1, kind = ._Block, text = "@block { @mut : a }" },
        { depth = 2, kind = ._Declaration, text = "@mut : a" },
        { depth = 3, kind = ._Error, text = ": a" },
    }, { { message = "expected a name, found `:`", at = ":" } })

    // a body belongs to a construct, so a `@do` with none before it is an error
    expect_expression(t, "@block {\n    @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @do { a }\n}" },
        { depth = 2, kind = ._Error, text = "@do { a }" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })

    expect_expression(t, "@block {\n    x := @do { 1 }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x := @do { 1 }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x := @do { 1 }\n}" },
        { depth = 2, kind = ._Declaration, text = "x := @do { 1 }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Error, text = "@do { 1 }" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })

    // including on the line after a whole `@if` (the `@if` has its body already)
    expect_expression(t, "@block {\n    @if a @do { x }\n    @do { y }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @if a @do { x }\n    @do { y }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @if a @do { x }\n    @do { y }\n}" },
        { depth = 2, kind = ._If, text = "@if a @do { x }" },
        { depth = 3, kind = ._IfBranch, text = "@if a @do { x }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { x }" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "@do { y }" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })

    // after a label, a `@do` is taken as the `@block` it should be, so its lines still parse
    expect_expression(t, "@block {\n    $_l @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    $_l @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    $_l @do { a }\n}" },
        { depth = 2, kind = ._Block, text = "$_l @do { a }" },
        { depth = 3, kind = ._Label_Declared, text = "$_l" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@block`, `@if`, `@loop`, `@while` or `@for`, found `@do`", at = "@do" } })
}
