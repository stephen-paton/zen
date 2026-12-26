package zen0__tests__parser

import "core:testing"

@(test)
test_parse_loop_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@loop", {
        { depth = 0, kind = ._File, text = "@loop" },
        { depth = 1, kind = ._Loop_Bare, text = "@loop" },
    }, { { message = "expected `@do`, found the end of the file", at = "" } })

    expect_expression(t, "@loop a", {
        { depth = 0, kind = ._File, text = "@loop a" },
        { depth = 1, kind = ._Construction, text = "@loop a" },
        { depth = 2, kind = ._Loop_Bare, text = "@loop" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found `a`", at = "a" } })

    // the `@do` must follow the `@loop` on the same line (there is no condition for the body to follow)
    expect_expression(t, "@loop\n@do { a }", {
        { depth = 0, kind = ._File, text = "@loop\n@do { a }" },
        { depth = 1, kind = ._Loop_Bare, text = "@loop" },
    }, { { message = "expected `@do`, found a newline", at = "\n" } })
}
