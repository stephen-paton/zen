package zen0__tests__parser

import "core:testing"

@(test)
test_parse_edges :: proc(t: ^testing.T) {
    // newlines at a node's edges belong to its parent, so an unclosed construct ends at its last real token
    expect_expression(t, "@block {\n", {
        { depth = 0, kind = ._File, text = "@block {\n" },
        { depth = 1, kind = ._Block, text = "@block {" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    expect_expression(t, "(\n", {
        { depth = 0, kind = ._File, text = "(\n" },
        { depth = 1, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    expect_expression(t, "f(\n", {
        { depth = 0, kind = ._File, text = "f(\n" },
        { depth = 1, kind = ._Call, text = "f(" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    expect_expression(t, "{ a,\n", {
        { depth = 0, kind = ._File, text = "{ a,\n" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a," },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    expect_expression(t, "(p +\n]", {
        { depth = 0, kind = ._File, text = "(p +\n]" },
        { depth = 1, kind = ._Group, text = "(p +" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "p +" },
        { depth = 3, kind = ._Name_Referenced, text = "p" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    expect_file(t, "x :: (\n", {
        { depth = 0, kind = ._File, text = "x :: (\n" },
        { depth = 1, kind = ._Declaration, text = "x :: (" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    // including inside an interpolation cut off by the end of its line (whose errors name the end of the line)
    expect_expression(t, "\"@((\n)", {
        { depth = 0, kind = ._File, text = "\"@((\n)" },
        { depth = 1, kind = ._Literal_String, text = "\"@((" },
        { depth = 2, kind = ._Interpolation, text = "@((" },
        { depth = 3, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    expect_expression(t, "\"@(a +\nb", {
        { depth = 0, kind = ._File, text = "\"@(a +\nb" },
        { depth = 1, kind = ._Literal_String, text = "\"@(a +" },
        { depth = 2, kind = ._Interpolation, text = "@(a +" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "a +" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })
}
