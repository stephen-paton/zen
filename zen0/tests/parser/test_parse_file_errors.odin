package zen0__tests__parser

import "core:testing"

@(test)
test_parse_file_errors :: proc(t: ^testing.T) {
    // only declarations are allowed at the top level, and the next line still parses
    expect_file(t, "_a :: b\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: b\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: b" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected a declaration, found `_a`", at = "_a" } })

    expect_file(t, "x", {
        { depth = 0, kind = ._File, text = "x" },
        { depth = 1, kind = ._Declaration, text = "x" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
    }, { { message = "expected `:`, found the end of the file", at = "" } })

    expect_file(t, "x = y\nz :: w", {
        { depth = 0, kind = ._File, text = "x = y\nz :: w" },
        { depth = 1, kind = ._Declaration, text = "x = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "= y" },
        { depth = 1, kind = ._Declaration, text = "z :: w" },
        { depth = 2, kind = ._Name_Declared, text = "z" },
        { depth = 2, kind = ._Name_Referenced, text = "w" },
    }, { { message = "expected `:`, found `=`", at = "=" } })

    // a declaration without a value still needs a type
    expect_file(t, "x :\ny :: z", {
        { depth = 0, kind = ._File, text = "x :\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x :" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { { message = "expected a type, `:` or `=`, found a newline", at = "\n" } })

    // a declaration ends after its type, so anything else on the line is not part of it
    expect_file(t, "x : U8, y", {
        { depth = 0, kind = ._File, text = "x : U8, y" },
        { depth = 1, kind = ._Declaration, text = "x : U8" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 1, kind = ._Error, text = ", y" },
    }, { { message = "expected a newline, found `,`", at = "," } })

    expect_file(t, "x ::\ny :: z", {
        { depth = 0, kind = ._File, text = "x ::\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x ::" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { { message = "expected an expression, found a newline", at = "\n" } })

    // a bad value reports once, and is wrapped up to the end of the line
    expect_file(t, "x :: : y", {
        { depth = 0, kind = ._File, text = "x :: : y" },
        { depth = 1, kind = ._Declaration, text = "x :: : y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = ": y" },
    }, { { message = "expected an expression, found `:`", at = ":" } })

    // at the top level, recovery only stops at the end of the line, so a stray `}` is wrapped too
    expect_file(t, "x :: }\ny :: z", {
        { depth = 0, kind = ._File, text = "x :: }\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x :: }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "}" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { { message = "expected an expression, found `}`", at = "}" } })

    // the drop is not allowed at the top level
    expect_file(t, "_ = a", {
        { depth = 0, kind = ._File, text = "_ = a" },
        { depth = 1, kind = ._Error, text = "_ = a" },
    }, { { message = "expected a declaration, found `_`", at = "_" } })

    // one declaration per line
    expect_file(t, "a :: b c :: d", {
        { depth = 0, kind = ._File, text = "a :: b c :: d" },
        { depth = 1, kind = ._Declaration, text = "a :: b" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Error, text = "c :: d" },
    }, { { message = "expected a newline, found `c`", at = "c" } })

    // recovery skips nested braces whole, so their newlines do not stop it
    expect_file(t, "_a :: {\n    b,\n}\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: {\n    b,\n}\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: {\n    b,\n}" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected a declaration, found `_a`", at = "_a" } })
}
