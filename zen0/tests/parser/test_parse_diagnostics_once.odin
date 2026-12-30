package zen0__tests__parser

import "core:testing"

@(test)
test_parse_diagnostics_once :: proc(t: ^testing.T) {
    // a token has at most one diagnostic (the first, which explains it), so a stray `}` where an expression and the `)`
    // were both expected is reported once (as a stray closer)
    expect_expression(t, "(}", {
        { depth = 0, kind = ._File, text = "(}" },
        { depth = 1, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "`}` has no opening `{`", at = "}" } })

    expect_expression(t, "(\n}", {
        { depth = 0, kind = ._File, text = "(\n}" },
        { depth = 1, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    expect_expression(t, "(x ]", {
        { depth = 0, kind = ._File, text = "(x ]" },
        { depth = 1, kind = ._Group, text = "(x" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "`]` has no opening `[`", at = "]" } })

    // and what follows from the first problem at the same token isn't reported
    expect_expression(t, "(", {
        { depth = 0, kind = ._File, text = "(" },
        { depth = 1, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "@if", {
        { depth = 0, kind = ._File, text = "@if" },
        { depth = 1, kind = ._If, text = "@if" },
        { depth = 2, kind = ._Branch_If, text = "@if" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "@block {\n    x := (\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x := (\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x := (\n}" },
        { depth = 2, kind = ._Declaration, text = "x := (" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Group, text = "(" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    // except an opener with no closer, which is reported even where it has another diagnostic (which can't explain it)
    expect_file(t, "x :: [a", {
        { depth = 0, kind = ._File, text = "x :: [a" },
        { depth = 1, kind = ._Declaration, text = "x :: [a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "[a" },
    }, { { message = "expected an expression, found `[`", at = "[" }, { message = "`[` has no closing `]`", at = "[" } })
}
