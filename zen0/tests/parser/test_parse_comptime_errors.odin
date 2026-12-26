package zen0__tests__parser

import "core:testing"

@(test)
test_parse_comptime_errors :: proc(t: ^testing.T) {
    // compile-time names (before generics) and malformed `$` runs are not expressions, each reported once
    expect_expression(t, "@do { $T }", {
        { depth = 0, kind = ._File, text = "@do { $T }" },
        { depth = 1, kind = ._Block, text = "@do { $T }" },
        { depth = 2, kind = ._Error, text = "$T" },
    }, { { message = "expected an expression, found `$T`", at = "$T" } })

    expect_expression(t, "@do { $n }", {
        { depth = 0, kind = ._File, text = "@do { $n }" },
        { depth = 1, kind = ._Block, text = "@do { $n }" },
        { depth = 2, kind = ._Error, text = "$n" },
    }, { { message = "expected an expression, found `$n`", at = "$n" } })

    expect_expression(t, "@do { $9x }", {
        { depth = 0, kind = ._File, text = "@do { $9x }" },
        { depth = 1, kind = ._Block, text = "@do { $9x }" },
        { depth = 2, kind = ._Error, text = "$9x" },
    }, { { message = "expected an expression, found `$9x`", at = "$9x" } })

    expect_expression(t, "@do { $_ }", {
        { depth = 0, kind = ._File, text = "@do { $_ }" },
        { depth = 1, kind = ._Block, text = "@do { $_ }" },
        { depth = 2, kind = ._Error, text = "$_" },
    }, { { message = "expected an expression, found `$_`", at = "$_" } })

    expect_expression(t, "@do { $ }", {
        { depth = 0, kind = ._File, text = "@do { $ }" },
        { depth = 1, kind = ._Block, text = "@do { $ }" },
        { depth = 2, kind = ._Error, text = "$" },
    }, { { message = "expected an expression, found `$`", at = "$" } })

    expect_file(t, "x : $T = 1", {
        { depth = 0, kind = ._File, text = "x : $T = 1" },
        { depth = 1, kind = ._Declaration, text = "x : $T = 1" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "$T = 1" },
    }, { { message = "expected a type, `:` or `=`, found `$T`", at = "$T" } })
}
