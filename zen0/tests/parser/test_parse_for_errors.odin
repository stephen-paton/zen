package zen0__tests__parser

import "core:testing"

@(test)
test_parse_for_errors :: proc(t: ^testing.T) {
    // a `@for` needs a name
    expect_expression(t, "@for @in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for @in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for @in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for @in xs @do { a }" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected a name or `_`, found `@in`", at = "@in" } })

    expect_expression(t, "@for 5 @in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for 5 @in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for 5 @in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for 5 @in xs @do { a }" },
        { depth = 3, kind = ._Error, text = "5" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected a name or `_`, found `5`", at = "5" } })

    // `@mut` goes before a name, not a `_`
    expect_expression(t, "@for @mut _ @in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for @mut _ @in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for @mut _ @in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for @mut _ @in xs @do { a }" },
        { depth = 3, kind = ._Error, text = "_" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected a name, found `_`", at = "_" } })

    // its names are followed by `@in`
    expect_expression(t, "@for x xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x xs @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Error, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `,` or `@in`, found `xs`", at = "xs" } })

    expect_expression(t, "@for x @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `,` or `@in`, found `@do`", at = "@do" } })

    // it needs a source
    expect_expression(t, "@for x @in @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })

    expect_expression(t, "@for x @in xs, @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs, @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs, @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs, @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })

    // its sources are followed by `@do`
    expect_expression(t, "@for x @in xs ys @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs ys @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs ys @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs ys @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Error, text = "ys" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `,` or `@do`, found `ys`", at = "ys" } })

    expect_expression(t, "@for x @in xs", {
        { depth = 0, kind = ._File, text = "@for x @in xs" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
    }, { { message = "expected `,` or `@do`, found the end of the file", at = "" } })

    // a line can't end in `,` or `@in`
    expect_expression(t, "@for x,\n@in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x,\n@in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x,\n@in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x,\n@in xs @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected a name or `_`, found a newline", at = "\n" } })

    expect_expression(t, "@for x @in\nxs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in\nxs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // a blank line before the `@in` or the `@do` ends the header
    expect_expression(t, "@for x\n\n@in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x\n\n@in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x" },
        { depth = 2, kind = ._Branch_For, text = "@for x" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
    }, { { message = "expected `,` or `@in`, found a newline", at = "\n" } })

    expect_expression(t, "@block {\n    @for x @in xs\n\n    @do { a }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @for x @in xs\n\n    @do { a }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @for x @in xs\n\n    @do { a }\n}" },
        { depth = 2, kind = ._Loop_For, text = "@for x @in xs" },
        { depth = 3, kind = ._Branch_For, text = "@for x @in xs" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 2, kind = ._Error, text = "@do { a }" },
    }, { { message = "expected `,` or `@do`, found a newline", at = "\n" }, { message = "expected an expression, found `@do`", at = "@do" } })

    // a label goes before the `@for`, not its body
    expect_expression(t, "@for x @in xs $_l @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs $_l @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs $_l @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs $_l @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Error, text = "$_l" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `,` or `@do`, found `$_l`", at = "$_l" } })

    // an error in a source still lets the body parse
    expect_expression(t, "@for x @in xs + @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs + @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs + @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs + @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "xs +" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `@do`", at = "@do" } })
}
