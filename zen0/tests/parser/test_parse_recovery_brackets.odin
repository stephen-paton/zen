package zen0__tests__parser

import "core:testing"

@(test)
test_parse_recovery_brackets :: proc(t: ^testing.T) {
    // recovery never consumes the closer of a bracket still open around it, so a header that fails inside a call leaves
    // the call its `)`
    expect_expression(t, "f(@if c)", {
        { depth = 0, kind = ._File, text = "f(@if c)" },
        { depth = 1, kind = ._Call, text = "f(@if c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@if c" },
        { depth = 3, kind = ._If, text = "@if c" },
        { depth = 4, kind = ._IfBranch, text = "@if c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@while c)", {
        { depth = 0, kind = ._File, text = "f(@while c)" },
        { depth = 1, kind = ._Call, text = "f(@while c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@while c" },
        { depth = 3, kind = ._Loop_While, text = "@while c" },
        { depth = 4, kind = ._IfBranch, text = "@while c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@for x @in xs)", {
        { depth = 0, kind = ._File, text = "f(@for x @in xs)" },
        { depth = 1, kind = ._Call, text = "f(@for x @in xs)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@for x @in xs" },
        { depth = 3, kind = ._Loop_For, text = "@for x @in xs" },
        { depth = 4, kind = ._ForBranch, text = "@for x @in xs" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "xs" },
    }, { { message = "expected `,` or `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@for x y)", {
        { depth = 0, kind = ._File, text = "f(@for x y)" },
        { depth = 1, kind = ._Call, text = "f(@for x y)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@for x y" },
        { depth = 3, kind = ._Loop_For, text = "@for x y" },
        { depth = 4, kind = ._ForBranch, text = "@for x y" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Error, text = "y" },
    }, { { message = "expected `,` or `@in`, found `y`", at = "y" } })

    expect_expression(t, "f((x : I32) I32)", {
        { depth = 0, kind = ._File, text = "f((x : I32) I32)" },
        { depth = 1, kind = ._Call, text = "f((x : I32) I32)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(x : I32) I32" },
        { depth = 3, kind = ._Literal_Procedure, text = "(x : I32) I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "I32" },
    }, { { message = "expected `->` or `@do`, found `I32`", at = "I32" } })

    expect_expression(t, "f((x : I32) -> ..<5)", {
        { depth = 0, kind = ._File, text = "f((x : I32) -> ..<5)" },
        { depth = 1, kind = ._Call, text = "f((x : I32) -> ..<5)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(x : I32) -> ..<5" },
        { depth = 3, kind = ._Literal_Procedure, text = "(x : I32) -> ..<5" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "..<5" },
    }, { { message = "expected a type, found `..<`", at = "..<" } })

    // and nothing inside an unclosed bracket can consume a closer that belongs further out
    expect_expression(t, "f(@block { a b )", {
        { depth = 0, kind = ._File, text = "f(@block { a b )" },
        { depth = 1, kind = ._Call, text = "f(@block { a b )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@block { a b" },
        { depth = 3, kind = ._Block, text = "@block { a b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "b" },
    }, { { message = "expected a newline, found `b`", at = "b" }, { message = "expected `}`, found `)`", at = ")" } })

    expect_expression(t, "f({ a b )", {
        { depth = 0, kind = ._File, text = "f({ a b )" },
        { depth = 1, kind = ._Call, text = "f({ a b )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "{ a b" },
        { depth = 3, kind = ._Literal_Brace, text = "{ a b" },
        { depth = 4, kind = ._Unsettled_BraceItem, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "b" },
    }, { { message = "expected `,` or `}`, found `b`", at = "b" }, { message = "expected `}`, found `)`", at = ")" } })

    expect_expression(t, "(@block {\n    a\n)", {
        { depth = 0, kind = ._File, text = "(@block {\n    a\n)" },
        { depth = 1, kind = ._Group, text = "(@block {\n    a\n)" },
        { depth = 2, kind = ._Block, text = "@block {\n    a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `}`, found `)`", at = ")" } })

    // a closer closes anything left open inside it
    expect_expression(t, "({ a )", {
        { depth = 0, kind = ._File, text = "({ a )" },
        { depth = 1, kind = ._Group, text = "({ a )" },
        { depth = 2, kind = ._Literal_Brace, text = "{ a" },
        { depth = 3, kind = ._Unsettled_BraceItem, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `}`, found `)`", at = ")" } })

    // a closer with no opener is still consumed, as an error
    expect_file(t, "x :: a )", {
        { depth = 0, kind = ._File, text = "x :: a )" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = ")" },
    }, { { message = "expected a newline, found `)`", at = ")" } })

    expect_file(t, "x :: a\n)\ny :: b", {
        { depth = 0, kind = ._File, text = "x :: a\n)\ny :: b" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = ")" },
        { depth = 1, kind = ._Declaration, text = "y :: b" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "expected a declaration, found `)`", at = ")" } })
}
