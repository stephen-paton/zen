package zen0__tests__parser

import "core:testing"

@(test)
test_parse_newlines_blank :: proc(t: ^testing.T) {
    // a blank line stops a continuation, so an operator line after one starts a line of its own
    expect_expression(t, "@block {\n    x := a\n\n    + b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x := a\n\n    + b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x := a\n\n    + b\n}" },
        { depth = 2, kind = ._Declaration, text = "x := a" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "+ b" },
    }, { { message = "expected an expression, found `+`", at = "+" } })

    // even one that can start an expression
    expect_expression(t, "@block {\n    x := a\n\n    -b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x := a\n\n    -b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x := a\n\n    -b\n}" },
        { depth = 2, kind = ._Declaration, text = "x := a" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Prefix_Arithmetic, text = "-b" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
    })

    // a comment line doesn't stop it, but a blank line after the comment does
    expect_file(t, "total := base\n    |- members only\n\n    - discount", {
        { depth = 0, kind = ._File, text = "total := base\n    |- members only\n\n    - discount" },
        { depth = 1, kind = ._Declaration, text = "total := base" },
        { depth = 2, kind = ._Name_Declared, text = "total" },
        { depth = 2, kind = ._Name_Referenced, text = "base" },
        { depth = 1, kind = ._Error, text = "- discount" },
    }, { { message = "expected a declaration, found `-`", at = "-" } })

    // a comment line may sit between a condition and its `@do`
    expect_expression(t, "@if a\n    |- why\n    @do { go() }", {
        { depth = 0, kind = ._File, text = "@if a\n    |- why\n    @do { go() }" },
        { depth = 1, kind = ._If, text = "@if a\n    |- why\n    @do { go() }" },
        { depth = 2, kind = ._Branch_If, text = "@if a\n    |- why\n    @do { go() }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { go() }" },
        { depth = 4, kind = ._Call, text = "go()" },
        { depth = 5, kind = ._Name_Referenced, text = "go" },
    })
}
