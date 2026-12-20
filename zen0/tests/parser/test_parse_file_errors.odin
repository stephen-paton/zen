package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_parse_file_errors :: proc(t: ^testing.T) {
    // only declarations are allowed at the top level, and the next line still parses
    expect_file(t, "_a :: b\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: b\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: b" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { parser.Problem_Expected { categories = { ._Declaration } } })

    expect_file(t, "x", {
        { depth = 0, kind = ._File, text = "x" },
        { depth = 1, kind = ._Declaration, text = "x" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
    }, { parser.Problem_Expected { tokens = { ._Colon } } })

    expect_file(t, "x = y\nz :: w", {
        { depth = 0, kind = ._File, text = "x = y\nz :: w" },
        { depth = 1, kind = ._Declaration, text = "x = y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "= y" },
        { depth = 1, kind = ._Declaration, text = "z :: w" },
        { depth = 2, kind = ._Name_Declared, text = "z" },
        { depth = 2, kind = ._Name_Referenced, text = "w" },
    }, { parser.Problem_Expected { tokens = { ._Colon } } })

    // a declaration without a value still needs a type
    expect_file(t, "x :\ny :: z", {
        { depth = 0, kind = ._File, text = "x :\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x :" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { parser.Problem_Expected { tokens = { ._Colon, ._Equals }, categories = { ._Type } } })

    // a declaration ends after its type, so anything else on the line is not part of it
    expect_file(t, "x : U8, y", {
        { depth = 0, kind = ._File, text = "x : U8, y" },
        { depth = 1, kind = ._Declaration, text = "x : U8" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "U8" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 1, kind = ._Error, text = ", y" },
    }, { parser.Problem_Expected { tokens = { ._Newline } } })

    expect_file(t, "x ::\ny :: z", {
        { depth = 0, kind = ._File, text = "x ::\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x ::" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { parser.Problem_Expected { categories = { ._Expression } } })

    // a bad value reports once, and is wrapped up to the end of the line
    expect_file(t, "x :: : y", {
        { depth = 0, kind = ._File, text = "x :: : y" },
        { depth = 1, kind = ._Declaration, text = "x :: : y" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = ": y" },
    }, { parser.Problem_Expected { categories = { ._Expression } } })

    // at the top level, recovery only stops at the end of the line, so a stray `}` is wrapped too
    expect_file(t, "x :: }\ny :: z", {
        { depth = 0, kind = ._File, text = "x :: }\ny :: z" },
        { depth = 1, kind = ._Declaration, text = "x :: }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Error, text = "}" },
        { depth = 1, kind = ._Declaration, text = "y :: z" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "z" },
    }, { parser.Problem_Expected { categories = { ._Expression } } })

    // the drop is not allowed at the top level
    expect_file(t, "_ = a", {
        { depth = 0, kind = ._File, text = "_ = a" },
        { depth = 1, kind = ._Error, text = "_ = a" },
    }, { parser.Problem_Expected { categories = { ._Declaration } } })

    // one declaration per line
    expect_file(t, "a :: b c :: d", {
        { depth = 0, kind = ._File, text = "a :: b c :: d" },
        { depth = 1, kind = ._Declaration, text = "a :: b" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Error, text = "c :: d" },
    }, { parser.Problem_Expected { tokens = { ._Newline } } })

    // recovery skips nested braces whole, so their newlines do not stop it
    expect_file(t, "_a :: {\n    b,\n}\nc :: d", {
        { depth = 0, kind = ._File, text = "_a :: {\n    b,\n}\nc :: d" },
        { depth = 1, kind = ._Error, text = "_a :: {\n    b,\n}" },
        { depth = 1, kind = ._Declaration, text = "c :: d" },
        { depth = 2, kind = ._Name_Declared, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    }, { parser.Problem_Expected { categories = { ._Declaration } } })
}
