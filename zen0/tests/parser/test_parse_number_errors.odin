package zen0__tests__parser

import "core:testing"

@(test)
test_parse_number_errors :: proc(t: ^testing.T) {
    // a value can't be constructed from, so what follows a number ends the line
    expect_file(t, "a :: 1 x", {
        { depth = 0, kind = ._File, text = "a :: 1 x" },
        { depth = 1, kind = ._Declaration, text = "a :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Error, text = "x" },
    }, { { message = "expected a newline, found `x`", at = "x" } })

    expect_file(t, "a :: 1 2\nb :: c", {
        { depth = 0, kind = ._File, text = "a :: 1 2\nb :: c" },
        { depth = 1, kind = ._Declaration, text = "a :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Error, text = "2" },
        { depth = 1, kind = ._Declaration, text = "b :: c" },
        { depth = 2, kind = ._Name_Declared, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected a newline, found `2`", at = "2" } })
}
