package zen0__tests__parser

import "core:testing"

@(test)
test_parse_string_errors :: proc(t: ^testing.T) {
    // a missing closer was reported by the lexer, so the parser reports nothing
    expect_expression(t, "\"abc", {
        { depth = 0, kind = ._File, text = "\"abc" },
        { depth = 1, kind = ._Literal_String, text = "\"abc" },
    })

    expect_expression(t, "\"x @(name", {
        { depth = 0, kind = ._File, text = "\"x @(name" },
        { depth = 1, kind = ._Literal_String, text = "\"x @(name" },
        { depth = 2, kind = ._Interpolation, text = "@(name" },
        { depth = 3, kind = ._Name_Referenced, text = "name" },
    })

    expect_expression(t, "\"@(a)", {
        { depth = 0, kind = ._File, text = "\"@(a)" },
        { depth = 1, kind = ._Literal_String, text = "\"@(a)" },
        { depth = 2, kind = ._Interpolation, text = "@(a)" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "\"@(\"b", {
        { depth = 0, kind = ._File, text = "\"@(\"b" },
        { depth = 1, kind = ._Literal_String, text = "\"@(\"b" },
        { depth = 2, kind = ._Interpolation, text = "@(\"b" },
        { depth = 3, kind = ._Literal_String, text = "\"b" },
    })

    // an empty interpolation
    expect_expression(t, "\"@()\"", {
        { depth = 0, kind = ._File, text = "\"@()\"" },
        { depth = 1, kind = ._Literal_String, text = "\"@()\"" },
        { depth = 2, kind = ._Interpolation, text = "@()" },
    }, { { message = "expected an expression, found `)`", at = ")" } })

    // an interpolation holds one expression, so anything else before its `)` is an error
    expect_expression(t, "\"@(a b c)\"", {
        { depth = 0, kind = ._File, text = "\"@(a b c)\"" },
        { depth = 1, kind = ._Literal_String, text = "\"@(a b c)\"" },
        { depth = 2, kind = ._Interpolation, text = "@(a b c)" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Error, text = "b c" },
    }, { { message = "expected `)`, found `b`", at = "b" } })

    expect_expression(t, "\"@(, a)\"", {
        { depth = 0, kind = ._File, text = "\"@(, a)\"" },
        { depth = 1, kind = ._Literal_String, text = "\"@(, a)\"" },
        { depth = 2, kind = ._Interpolation, text = "@(, a)" },
        { depth = 3, kind = ._Error, text = ", a" },
    }, { { message = "expected an expression, found `,`", at = "," } })

    // an interpolation ends where the lexer ended it, so an open call inside it stops at the end of its line
    expect_file(t, "x :: \"@(f(a\ny :: g(b)", {
        { depth = 0, kind = ._File, text = "x :: \"@(f(a\ny :: g(b)" },
        { depth = 1, kind = ._Declaration, text = "x :: \"@(f(a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Literal_String, text = "\"@(f(a" },
        { depth = 3, kind = ._Interpolation, text = "@(f(a" },
        { depth = 4, kind = ._Call, text = "f(a" },
        { depth = 5, kind = ._Name_Referenced, text = "f" },
        { depth = 5, kind = ._Argument, text = "a" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Declaration, text = "y :: g(b)" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Call, text = "g(b)" },
        { depth = 3, kind = ._Name_Referenced, text = "g" },
        { depth = 3, kind = ._Argument, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected `)`, found a newline", at = "\n" } })

    expect_file(t, "m :=\n    |\"a @(f(x\n    |\"b\nn :: 1", {
        { depth = 0, kind = ._File, text = "m :=\n    |\"a @(f(x\n    |\"b\nn :: 1" },
        { depth = 1, kind = ._Declaration, text = "m :=\n    |\"a @(f(x\n    |\"b" },
        { depth = 2, kind = ._Name_Declared, text = "m" },
        { depth = 2, kind = ._Literal_String, text = "|\"a @(f(x\n    |\"b" },
        { depth = 3, kind = ._Interpolation, text = "@(f(x" },
        { depth = 4, kind = ._Call, text = "f(x" },
        { depth = 5, kind = ._Name_Referenced, text = "f" },
        { depth = 5, kind = ._Argument, text = "x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
        { depth = 1, kind = ._Declaration, text = "n :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "n" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "expected `)`, found `|\"`", at = "|\"" } })

    // a string is a value, so what follows it ends the line
    expect_file(t, "x :: \"a\" \"b\"", {
        { depth = 0, kind = ._File, text = "x :: \"a\" \"b\"" },
        { depth = 1, kind = ._Declaration, text = "x :: \"a\"" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Literal_String, text = "\"a\"" },
        { depth = 1, kind = ._Error, text = "\"b\"" },
    }, { { message = "expected a newline, found `\"`", at = "\"" } })

    // a `|"` line continues the line before it, so it can't start a line of its own
    expect_file(t, "x :: 1\n|\"a", {
        { depth = 0, kind = ._File, text = "x :: 1\n|\"a" },
        { depth = 1, kind = ._Declaration, text = "x :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Error, text = "|\"a" },
    }, { { message = "expected a newline, found `|\"`", at = "|\"" } })

    // a misplaced `@raw` is trivia (the lexer has reported it)
    expect_file(t, "x :: @raw 5", {
        { depth = 0, kind = ._File, text = "x :: @raw 5" },
        { depth = 1, kind = ._Declaration, text = "x :: @raw 5" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Literal_Number, text = "5" },
    })
}
