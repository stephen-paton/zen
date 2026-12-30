package zen0__tests__parser

import "core:testing"

@(test)
test_parse_return :: proc(t: ^testing.T) {
    // a return leaves the procedure with a value
    expect_expression(t, "@block {\n    @return x * x\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return x * x\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return x * x\n}" },
        { depth = 2, kind = ._Return, text = "@return x * x" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x * x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
    })

    // or with nothing, when it has no result
    expect_expression(t, "@block {\n    @return\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return\n}" },
        { depth = 2, kind = ._Return, text = "@return" },
    })

    // its value can be any expression
    expect_expression(t, "@block {\n    @return @if c @do {\n        @give a\n    } @else @do {\n        @give b\n    }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return @if c @do {\n        @give a\n    } @else @do {\n        @give b\n    }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return @if c @do {\n        @give a\n    } @else @do {\n        @give b\n    }\n}" },
        { depth = 2, kind = ._Return, text = "@return @if c @do {\n        @give a\n    } @else @do {\n        @give b\n    }" },
        { depth = 3, kind = ._If, text = "@if c @do {\n        @give a\n    } @else @do {\n        @give b\n    }" },
        { depth = 4, kind = ._Branch_If, text = "@if c @do {\n        @give a\n    }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 5, kind = ._Body, text = "@do {\n        @give a\n    }" },
        { depth = 6, kind = ._Give, text = "@give a" },
        { depth = 7, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Branch_If, text = "@else @do {\n        @give b\n    }" },
        { depth = 5, kind = ._Body, text = "@do {\n        @give b\n    }" },
        { depth = 6, kind = ._Give, text = "@give b" },
        { depth = 7, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@block {\n    @return 0..<n\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return 0..<n\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return 0..<n\n}" },
        { depth = 2, kind = ._Return, text = "@return 0..<n" },
        { depth = 3, kind = ._Range, text = "0..<n" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
    })

    // a label after it begins the value (a return names no block)
    expect_expression(t, "@block {\n    @return $_a @block {\n        @give 1\n    }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @return $_a @block {\n        @give 1\n    }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @return $_a @block {\n        @give 1\n    }\n}" },
        { depth = 2, kind = ._Return, text = "@return $_a @block {\n        @give 1\n    }" },
        { depth = 3, kind = ._Block, text = "$_a @block {\n        @give 1\n    }" },
        { depth = 4, kind = ._Label_Declared, text = "$_a" },
        { depth = 4, kind = ._Give, text = "@give 1" },
        { depth = 5, kind = ._Literal_Number, text = "1" },
    })

    // it can be the line of any body
    expect_expression(t, "@if c @do {\n    @return x\n}", {
        { depth = 0, kind = ._File, text = "@if c @do {\n    @return x\n}" },
        { depth = 1, kind = ._If, text = "@if c @do {\n    @return x\n}" },
        { depth = 2, kind = ._Branch_If, text = "@if c @do {\n    @return x\n}" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return x\n}" },
        { depth = 4, kind = ._Return, text = "@return x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
    })
}
