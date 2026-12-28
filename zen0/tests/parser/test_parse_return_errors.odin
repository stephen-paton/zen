package zen0__tests__parser

import "core:testing"

@(test)
test_parse_return_errors :: proc(t: ^testing.T) {
    // what follows a bare return on its line is left over
    expect_expression(t, "@block {\n    @return )\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return )\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return )\n}" },
        { depth = 2, kind = ._Return, text = "@return" },
        { depth = 2, kind = ._Error, text = ")" },
    }, { { message = "expected a newline, found `)`", at = ")" } })

    expect_expression(t, "@block {\n    @return @return\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return @return\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return @return\n}" },
        { depth = 2, kind = ._Return, text = "@return" },
        { depth = 2, kind = ._Error, text = "@return" },
    }, { { message = "expected a newline, found `@return`", at = "@return" } })

    // a value that fails to parse is wrapped up to the end of the line
    expect_expression(t, "@block {\n    @return x +\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return x +\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return x +\n}" },
        { depth = 2, kind = ._Return, text = "@return x +" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x +" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })
}
