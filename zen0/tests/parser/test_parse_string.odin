package zen0__tests__parser

import "core:testing"

@(test)
test_parse_string :: proc(t: ^testing.T) {
    expect_expression(t, "\"abc\"", {
        { depth = 0, kind = ._File, text = "\"abc\"" },
        { depth = 1, kind = ._Literal_String, text = "\"abc\"" },
    })

    // each interpolation is a node holding its expression
    expect_expression(t, "\"Hi @(name)!\"", {
        { depth = 0, kind = ._File, text = "\"Hi @(name)!\"" },
        { depth = 1, kind = ._Literal_String, text = "\"Hi @(name)!\"" },
        { depth = 2, kind = ._Interpolation, text = "@(name)" },
        { depth = 3, kind = ._Name_Referenced, text = "name" },
    })

    expect_expression(t, "\"@(a)@(f(b))\"", {
        { depth = 0, kind = ._File, text = "\"@(a)@(f(b))\"" },
        { depth = 1, kind = ._Literal_String, text = "\"@(a)@(f(b))\"" },
        { depth = 2, kind = ._Interpolation, text = "@(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Interpolation, text = "@(f(b))" },
        { depth = 3, kind = ._Call, text = "f(b)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "b" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
    })

    // a string inside an interpolation is a string of its own
    expect_expression(t, "\"a @(\"b @(c)\") d\"", {
        { depth = 0, kind = ._File, text = "\"a @(\"b @(c)\") d\"" },
        { depth = 1, kind = ._Literal_String, text = "\"a @(\"b @(c)\") d\"" },
        { depth = 2, kind = ._Interpolation, text = "@(\"b @(c)\")" },
        { depth = 3, kind = ._Literal_String, text = "\"b @(c)\"" },
        { depth = 4, kind = ._Interpolation, text = "@(c)" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    })

    // a `@raw` belongs to its string
    expect_expression(t, "@raw \"C:\\dir\"", {
        { depth = 0, kind = ._File, text = "@raw \"C:\\dir\"" },
        { depth = 1, kind = ._Literal_String, text = "@raw \"C:\\dir\"" },
    })

    // a run of `|"` lines is one string (comment lines may sit among them), which can start on the line after the
    // declaration
    expect_file(t, "m :=\n    |\"Dear @(name),\n    |- c -|\n    |\"\n    @raw |\"C:\\p\nn :: 1", {
        { depth = 0, kind = ._File, text = "m :=\n    |\"Dear @(name),\n    |- c -|\n    |\"\n    @raw |\"C:\\p\nn :: 1" },
        { depth = 1, kind = ._Declaration, text = "m :=\n    |\"Dear @(name),\n    |- c -|\n    |\"\n    @raw |\"C:\\p" },
        { depth = 2, kind = ._Name_Declared, text = "m" },
        { depth = 2, kind = ._Literal_String, text = "|\"Dear @(name),\n    |- c -|\n    |\"\n    @raw |\"C:\\p" },
        { depth = 3, kind = ._Interpolation, text = "@(name)" },
        { depth = 4, kind = ._Name_Referenced, text = "name" },
        { depth = 1, kind = ._Declaration, text = "n :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "n" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })

    // but a blank line ends the run, so a `|"` line after one starts a line of its own
    expect_file(t, "m :=\n    |\"a\n\n    |\"b\nn :: 1", {
        { depth = 0, kind = ._File, text = "m :=\n    |\"a\n\n    |\"b\nn :: 1" },
        { depth = 1, kind = ._Declaration, text = "m :=\n    |\"a" },
        { depth = 2, kind = ._Name_Declared, text = "m" },
        { depth = 2, kind = ._Literal_String, text = "|\"a" },
        { depth = 1, kind = ._Error, text = "|\"b" },
        { depth = 1, kind = ._Declaration, text = "n :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "n" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "expected a declaration, found `|\"`", at = "|\"" } })

    // and the same before the first `|"` line
    expect_file(t, "m :=\n\n    |\"a\nn :: 1", {
        { depth = 0, kind = ._File, text = "m :=\n\n    |\"a\nn :: 1" },
        { depth = 1, kind = ._Declaration, text = "m :=" },
        { depth = 2, kind = ._Name_Declared, text = "m" },
        { depth = 1, kind = ._Error, text = "|\"a" },
        { depth = 1, kind = ._Declaration, text = "n :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "n" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "expected an expression, found a newline", at = "\n" }, { message = "expected a declaration, found `|\"`", at = "|\"" } })

    // a string is a value, so it can be the value of a construction or an argument
    expect_file(t, "a :: T \"x\"\nb :: f(@raw \"y\", |\"z\n)", {
        { depth = 0, kind = ._File, text = "a :: T \"x\"\nb :: f(@raw \"y\", |\"z\n)" },
        { depth = 1, kind = ._Declaration, text = "a :: T \"x\"" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Construction, text = "T \"x\"" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Literal_String, text = "\"x\"" },
        { depth = 1, kind = ._Declaration, text = "b :: f(@raw \"y\", |\"z\n)" },
        { depth = 2, kind = ._Name_Declared, text = "b" },
        { depth = 2, kind = ._Call, text = "f(@raw \"y\", |\"z\n)" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "@raw \"y\"" },
        { depth = 4, kind = ._Literal_String, text = "@raw \"y\"" },
        { depth = 3, kind = ._Argument, text = "|\"z" },
        { depth = 4, kind = ._Literal_String, text = "|\"z" },
    })
}
