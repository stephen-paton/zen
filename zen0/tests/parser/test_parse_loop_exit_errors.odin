package zen0__tests__parser

import "core:testing"

@(test)
test_parse_loop_exit_errors :: proc(t: ^testing.T) {
    // a break or a continue carries no value
    expect_expression(t, "@block { @break x }", {
        { depth = 0, kind = ._File, text = "@block { @break x }" },
        { depth = 1, kind = ._Block, text = "@block { @break x }" },
        { depth = 2, kind = ._Break, text = "@break" },
        { depth = 2, kind = ._Error, text = "x" },
    }, { { message = "expected a newline, found `x`", at = "x" } })

    expect_expression(t, "@block { @break $_l x }", {
        { depth = 0, kind = ._File, text = "@block { @break $_l x }" },
        { depth = 1, kind = ._Block, text = "@block { @break $_l x }" },
        { depth = 2, kind = ._Break, text = "@break $_l" },
        { depth = 3, kind = ._Label_Referenced, text = "$_l" },
        { depth = 2, kind = ._Error, text = "x" },
    }, { { message = "expected a newline, found `x`", at = "x" } })

    expect_expression(t, "@block { @continue x }", {
        { depth = 0, kind = ._File, text = "@block { @continue x }" },
        { depth = 1, kind = ._Block, text = "@block { @continue x }" },
        { depth = 2, kind = ._Continue, text = "@continue" },
        { depth = 2, kind = ._Error, text = "x" },
    }, { { message = "expected a newline, found `x`", at = "x" } })

    // they are lines, not expressions
    expect_expression(t, "@block { x := @break }", {
        { depth = 0, kind = ._File, text = "@block { x := @break }" },
        { depth = 1, kind = ._Block, text = "@block { x := @break }" },
        { depth = 2, kind = ._Declaration, text = "x := @break" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Error, text = "@break" },
    }, { { message = "expected an expression, found `@break`", at = "@break" } })

    expect_expression(t, "@block { f(@continue) }", {
        { depth = 0, kind = ._File, text = "@block { f(@continue) }" },
        { depth = 1, kind = ._Block, text = "@block { f(@continue) }" },
        { depth = 2, kind = ._Call, text = "f(@continue)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Error, text = "@continue" },
    }, { { message = "expected an expression, found `@continue`", at = "@continue" } })

    // only declarations are allowed at the top level
    expect_file(t, "@break\nx :: b", {
        { depth = 0, kind = ._File, text = "@break\nx :: b" },
        { depth = 1, kind = ._Error, text = "@break" },
        { depth = 1, kind = ._Declaration, text = "x :: b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected a declaration, found `@break`", at = "@break" } })
}
