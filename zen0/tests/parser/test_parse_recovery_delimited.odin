package zen0__tests__parser

import "core:testing"

@(test)
test_parse_recovery_delimited :: proc(t: ^testing.T) {
    // recovery never consumes the closer of a delimited region still open around it, so a header that fails inside a
    // call leaves the call its `)`
    expect_expression(t, "f(@if c)", {
        { depth = 0, kind = ._File, text = "f(@if c)" },
        { depth = 1, kind = ._Call, text = "f(@if c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@if c" },
        { depth = 3, kind = ._If, text = "@if c" },
        { depth = 4, kind = ._Branch_If, text = "@if c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@while c)", {
        { depth = 0, kind = ._File, text = "f(@while c)" },
        { depth = 1, kind = ._Call, text = "f(@while c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@while c" },
        { depth = 3, kind = ._Loop_While, text = "@while c" },
        { depth = 4, kind = ._Branch_If, text = "@while c" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@for x @in xs)", {
        { depth = 0, kind = ._File, text = "f(@for x @in xs)" },
        { depth = 1, kind = ._Call, text = "f(@for x @in xs)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@for x @in xs" },
        { depth = 3, kind = ._Loop_For, text = "@for x @in xs" },
        { depth = 4, kind = ._Branch_For, text = "@for x @in xs" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "xs" },
    }, { { message = "expected `,` or `@do`, found `)`", at = ")" } })

    expect_expression(t, "f(@for x y)", {
        { depth = 0, kind = ._File, text = "f(@for x y)" },
        { depth = 1, kind = ._Call, text = "f(@for x y)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@for x y" },
        { depth = 3, kind = ._Loop_For, text = "@for x y" },
        { depth = 4, kind = ._Branch_For, text = "@for x y" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Error, text = "y" },
    }, { { message = "expected `,` or `@in`, found `y`", at = "y" } })

    expect_expression(t, "f((x : I32) I32)", {
        { depth = 0, kind = ._File, text = "f((x : I32) I32)" },
        { depth = 1, kind = ._Call, text = "f((x : I32) I32)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(x : I32) I32" },
        { depth = 3, kind = ._Literal_Procedure, text = "(x : I32) I32" },
        { depth = 4, kind = ._Signature, text = "(x : I32)" },
        { depth = 5, kind = ._Declaration, text = "x : I32" },
        { depth = 6, kind = ._Name_Declared, text = "x" },
        { depth = 6, kind = ._TypeAnnotation, text = "I32" },
        { depth = 7, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "I32" },
    }, { { message = "expected `->` or `@do`, found `I32`", at = "I32" } })

    expect_expression(t, "f((x : I32) -> ..<5)", {
        { depth = 0, kind = ._File, text = "f((x : I32) -> ..<5)" },
        { depth = 1, kind = ._Call, text = "f((x : I32) -> ..<5)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(x : I32) -> ..<5" },
        { depth = 3, kind = ._Signature, text = "(x : I32) -> ..<5" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "..<5" },
    }, { { message = "expected a type, found `..<`", at = "..<" } })

    // and nothing inside an unclosed delimited region can consume a closer that belongs further out
    expect_expression(t, "f(@block { a b )", {
        { depth = 0, kind = ._File, text = "f(@block { a b )" },
        { depth = 1, kind = ._Call, text = "f(@block { a b )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@block { a b" },
        { depth = 3, kind = ._Block, text = "@block { a b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "b" },
    }, { { message = "`{` has no closing `}`", at = "{" }, { message = "expected a newline, found `b`", at = "b" } })

    expect_expression(t, "f({ a b )", {
        { depth = 0, kind = ._File, text = "f({ a b )" },
        { depth = 1, kind = ._Call, text = "f({ a b )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "{ a" },
        { depth = 3, kind = ._Literal_Brace, text = "{ a" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { { message = "`{` has no closing `}`", at = "{" }, { message = "expected `,` or `}`, found `b`", at = "b" } })

    expect_expression(t, "(@block {\n    a\n)", {
        { depth = 0, kind = ._File, text = "(@block {\n    a\n)" },
        { depth = 1, kind = ._Group, text = "(@block {\n    a\n)" },
        { depth = 2, kind = ._Block, text = "@block {\n    a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    // an opener with no closer is reported at the opener (not at an opener inside it that is closed)
    expect_expression(t, "f({ _a }", {
        { depth = 0, kind = ._File, text = "f({ _a }" },
        { depth = 1, kind = ._Call, text = "f({ _a }" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "{ _a }" },
        { depth = 3, kind = ._Literal_Brace, text = "{ _a }" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "_a" },
        { depth = 5, kind = ._Name_Referenced, text = "_a" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    // a closer closes anything left open inside it
    expect_expression(t, "({ a )", {
        { depth = 0, kind = ._File, text = "({ a )" },
        { depth = 1, kind = ._Group, text = "({ a )" },
        { depth = 2, kind = ._Literal_Brace, text = "{ a" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    // a closer with no opener is still consumed, as an error
    expect_file(t, "x :: a )", {
        { depth = 0, kind = ._File, text = "x :: a )" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = ")" },
    }, { { message = "`)` has no opening `(`", at = ")" } })

    expect_file(t, "x :: a\n)\ny :: b", {
        { depth = 0, kind = ._File, text = "x :: a\n)\ny :: b" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = ")" },
        { depth = 1, kind = ._Declaration, text = "y :: b" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    }, { { message = "`)` has no opening `(`", at = ")" } })

    // and recovery skips one as it skips any other token, so a body after it still parses
    expect_file(t, "x :: @if a } b @do { c }", {
        { depth = 0, kind = ._File, text = "x :: @if a } b @do { c }" },
        { depth = 1, kind = ._Declaration, text = "x :: @if a } b @do { c }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._If, text = "@if a } b @do { c }" },
        { depth = 3, kind = ._Branch_If, text = "@if a } b @do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "} b" },
        { depth = 4, kind = ._Body, text = "@do { c }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    }, { { message = "`}` has no opening `{`", at = "}" } })

    expect_file(t, "x :: @for a } @in xs @do { b }", {
        { depth = 0, kind = ._File, text = "x :: @for a } @in xs @do { b }" },
        { depth = 1, kind = ._Declaration, text = "x :: @for a } @in xs @do { b }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Loop_For, text = "@for a } @in xs @do { b }" },
        { depth = 3, kind = ._Branch_For, text = "@for a } @in xs @do { b }" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._Error, text = "}" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
    }, { { message = "`}` has no opening `{`", at = "}" } })

    expect_file(t, "x :: @for a @in xs } @do { b }", {
        { depth = 0, kind = ._File, text = "x :: @for a @in xs } @do { b }" },
        { depth = 1, kind = ._Declaration, text = "x :: @for a @in xs } @do { b }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Loop_For, text = "@for a @in xs } @do { b }" },
        { depth = 3, kind = ._Branch_For, text = "@for a @in xs } @do { b }" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 4, kind = ._Error, text = "}" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
    }, { { message = "`}` has no opening `{`", at = "}" } })

    expect_file(t, "x :: (a : I32) -> } @do { b }", {
        { depth = 0, kind = ._File, text = "x :: (a : I32) -> } @do { b }" },
        { depth = 1, kind = ._Declaration, text = "x :: (a : I32) -> } @do { b }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Literal_Procedure, text = "(a : I32) -> } @do { b }" },
        { depth = 3, kind = ._Signature, text = "(a : I32) -> }" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "}" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    }, { { message = "`}` has no opening `{`", at = "}" } })

    // inside a matched delimited region only its own closer ends anything, so a stray closer is consumed as an error
    // and the region still ends at its own closer
    expect_expression(t, "f(a ] b)", {
        { depth = 0, kind = ._File, text = "f(a ] b)" },
        { depth = 1, kind = ._Call, text = "f(a ] b)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "] b" },
    }, { { message = "`]` has no opening `[`", at = "]" } })

    expect_expression(t, "{ a ) b }", {
        { depth = 0, kind = ._File, text = "{ a ) b }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a ) b }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = ") b" },
    }, { { message = "`)` has no opening `(`", at = ")" } })

    expect_expression(t, "(x ] y)", {
        { depth = 0, kind = ._File, text = "(x ] y)" },
        { depth = 1, kind = ._Group, text = "(x ] y)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "] y" },
    }, { { message = "`]` has no opening `[`", at = "]" } })

    expect_expression(t, "f(@if c } d)", {
        { depth = 0, kind = ._File, text = "f(@if c } d)" },
        { depth = 1, kind = ._Call, text = "f(@if c } d)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@if c } d" },
        { depth = 3, kind = ._If, text = "@if c } d" },
        { depth = 4, kind = ._Branch_If, text = "@if c } d" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 5, kind = ._Error, text = "} d" },
    }, { { message = "`}` has no opening `{`", at = "}" } })

    expect_expression(t, "(x : I32 ]) -> I32 @do { }", {
        { depth = 0, kind = ._File, text = "(x : I32 ]) -> I32 @do { }" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32 ]) -> I32 @do { }" },
        { depth = 2, kind = ._Signature, text = "(x : I32 ]) -> I32" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Error, text = "]" },
        { depth = 3, kind = ._Result, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Body, text = "@do { }" },
    }, { { message = "`]` has no opening `[`", at = "]" } })

    expect_expression(t, "f(a b\n] )", {
        { depth = 0, kind = ._File, text = "f(a b\n] )" },
        { depth = 1, kind = ._Call, text = "f(a b\n] )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b\n]" },
    }, { { message = "expected `,` or `)`, found `b`", at = "b" }, { message = "`]` has no opening `[`", at = "]" } })

    expect_expression(t, "f({ a ] )", {
        { depth = 0, kind = ._File, text = "f({ a ] )" },
        { depth = 1, kind = ._Call, text = "f({ a ] )" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "{ a" },
        { depth = 3, kind = ._Literal_Brace, text = "{ a" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "]" },
    }, { { message = "`{` has no closing `}`", at = "{" }, { message = "`]` has no opening `[`", at = "]" } })

    // an unclosed inline delimited region still ends at a closer of another kind (most likely its own, mistyped)
    expect_expression(t, "f(a]", {
        { depth = 0, kind = ._File, text = "f(a]" },
        { depth = 1, kind = ._Call, text = "f(a" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    // and recovery stops there too, however deep inside the region it is
    expect_file(t, "x :: f(@if a } b @do { c }", {
        { depth = 0, kind = ._File, text = "x :: f(@if a } b @do { c }" },
        { depth = 1, kind = ._Declaration, text = "x :: f(@if a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Call, text = "f(@if a" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "@if a" },
        { depth = 4, kind = ._If, text = "@if a" },
        { depth = 5, kind = ._Branch_If, text = "@if a" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = "} b @do { c }" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "`}` has no opening `{`", at = "}" } })

    expect_file(t, "x :: f(@if a ] b @do { c }", {
        { depth = 0, kind = ._File, text = "x :: f(@if a ] b @do { c }" },
        { depth = 1, kind = ._Declaration, text = "x :: f(@if a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Call, text = "f(@if a" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "@if a" },
        { depth = 4, kind = ._If, text = "@if a" },
        { depth = 5, kind = ._Branch_If, text = "@if a" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = "] b @do { c }" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "`]` has no opening `[`", at = "]" } })

    // but a block or a body without a closer ends where indentation ends it, so a stray closer in it is skipped like
    // any other token, and the lines after it stay in the block
    expect_file(t, "f :: () @do {\n    a b ]\n    c\n\ny :: 1", {
        { depth = 0, kind = ._File, text = "f :: () @do {\n    a b ]\n    c\n\ny :: 1" },
        { depth = 1, kind = ._Declaration, text = "f :: () @do {\n    a b ]\n    c" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "() @do {\n    a b ]\n    c" },
        { depth = 3, kind = ._Signature, text = "()" },
        { depth = 3, kind = ._Body, text = "@do {\n    a b ]\n    c" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "b ]" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 1, kind = ._Declaration, text = "y :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`{` has no closing `}`", at = "{" }, { message = "expected a newline, found `b`", at = "b" }, { message = "`]` has no opening `[`", at = "]" } })

    expect_file(t, "f :: () @do {\n    a ]\n    @if b @do {\n        c )\n        d\n    e\n\ny :: 1", {
        { depth = 0, kind = ._File, text = "f :: () @do {\n    a ]\n    @if b @do {\n        c )\n        d\n    e\n\ny :: 1" },
        { depth = 1, kind = ._Declaration, text = "f :: () @do {\n    a ]\n    @if b @do {\n        c )\n        d\n    e" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "() @do {\n    a ]\n    @if b @do {\n        c )\n        d\n    e" },
        { depth = 3, kind = ._Signature, text = "()" },
        { depth = 3, kind = ._Body, text = "@do {\n    a ]\n    @if b @do {\n        c )\n        d\n    e" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Error, text = "]" },
        { depth = 4, kind = ._If, text = "@if b @do {\n        c )\n        d" },
        { depth = 5, kind = ._Branch_If, text = "@if b @do {\n        c )\n        d" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 6, kind = ._Body, text = "@do {\n        c )\n        d" },
        { depth = 7, kind = ._Name_Referenced, text = "c" },
        { depth = 7, kind = ._Error, text = ")" },
        { depth = 7, kind = ._Name_Referenced, text = "d" },
        { depth = 4, kind = ._Name_Referenced, text = "e" },
        { depth = 1, kind = ._Declaration, text = "y :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`{` has no closing `}`", at = "{" }, { message = "`]` has no opening `[`", at = "]" }, { message = "`{` has no closing `}`", at = "{" }, { message = "`)` has no opening `(`", at = ")" } })

    // after recovering from a bad list item, a list looks past newlines for its closer
    expect_expression(t, "f(a b\n)", {
        { depth = 0, kind = ._File, text = "f(a b\n)" },
        { depth = 1, kind = ._Call, text = "f(a b\n)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { { message = "expected `,` or `)`, found `b`", at = "b" } })

    expect_expression(t, "{ a b\n}", {
        { depth = 0, kind = ._File, text = "{ a b\n}" },
        { depth = 1, kind = ._Literal_Brace, text = "{ a b\n}" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Error, text = "b" },
    }, { { message = "expected `,` or `}`, found `b`", at = "b" } })

    expect_expression(t, "(a : I32 = 1 2\n) @do { }", {
        { depth = 0, kind = ._File, text = "(a : I32 = 1 2\n) @do { }" },
        { depth = 1, kind = ._Literal_Procedure, text = "(a : I32 = 1 2\n) @do { }" },
        { depth = 2, kind = ._Signature, text = "(a : I32 = 1 2\n)" },
        { depth = 3, kind = ._Declaration, text = "a : I32 = 1" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Error, text = "2" },
        { depth = 2, kind = ._Body, text = "@do { }" },
    }, { { message = "expected `,` or `)`, found `2`", at = "2" } })

    // recovery skips a delimited region or an interpolation that has a closer whole, through that closer
    expect_expression(t, "f(x \"@(,)\" y)", {
        { depth = 0, kind = ._File, text = "f(x \"@(,)\" y)" },
        { depth = 1, kind = ._Call, text = "f(x \"@(,)\" y)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "\"@(,)\" y" },
    }, { { message = "expected `,` or `)`, found `\"`", at = "\"" } })

    expect_file(t, "(]\n)\nx :: a", {
        { depth = 0, kind = ._File, text = "(]\n)\nx :: a" },
        { depth = 1, kind = ._Error, text = "(]\n)" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected a declaration, found `(`", at = "(" }, { message = "`]` has no opening `[`", at = "]" } })

    // an opener with no closer is reported even when recovery skips it
    expect_file(t, "x :: a b (c", {
        { depth = 0, kind = ._File, text = "x :: a b (c" },
        { depth = 1, kind = ._Declaration, text = "x :: a" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 1, kind = ._Error, text = "b (c" },
    }, { { message = "expected a newline, found `b`", at = "b" }, { message = "`(` has no closing `)`", at = "(" } })

    // where an opener has no closer, indentation guides the matching, so a missing `}` is blamed on the opener whose
    // lines it belongs to, and the declarations after it still parse
    expect_file(t, "count :: (@mut n : I32) @do {\n    @while n > 0 @do {\n        n -= 1\n}\n\nz :: 1\n", {
        { depth = 0, kind = ._File, text = "count :: (@mut n : I32) @do {\n    @while n > 0 @do {\n        n -= 1\n}\n\nz :: 1\n" },
        { depth = 1, kind = ._Declaration, text = "count :: (@mut n : I32) @do {\n    @while n > 0 @do {\n        n -= 1\n}" },
        { depth = 2, kind = ._Name_Declared, text = "count" },
        { depth = 2, kind = ._Literal_Procedure, text = "(@mut n : I32) @do {\n    @while n > 0 @do {\n        n -= 1\n}" },
        { depth = 3, kind = ._Signature, text = "(@mut n : I32)" },
        { depth = 4, kind = ._Declaration, text = "@mut n : I32" },
        { depth = 5, kind = ._Name_Declared, text = "n" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @while n > 0 @do {\n        n -= 1\n}" },
        { depth = 4, kind = ._Loop_While, text = "@while n > 0 @do {\n        n -= 1" },
        { depth = 5, kind = ._Branch_If, text = "@while n > 0 @do {\n        n -= 1" },
        { depth = 6, kind = ._Operation_Binary_Comparison, text = "n > 0" },
        { depth = 7, kind = ._Name_Referenced, text = "n" },
        { depth = 7, kind = ._Literal_Number, text = "0" },
        { depth = 6, kind = ._Body, text = "@do {\n        n -= 1" },
        { depth = 7, kind = ._Assignment_Compound, text = "n -= 1" },
        { depth = 8, kind = ._Name_Referenced, text = "n" },
        { depth = 8, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Declaration, text = "z :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "z" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    // an unclosed region ends before the next line indented no deeper than its own
    expect_file(t, "x :: f(a, b\ny :: 1\n", {
        { depth = 0, kind = ._File, text = "x :: f(a, b\ny :: 1\n" },
        { depth = 1, kind = ._Declaration, text = "x :: f(a, b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Call, text = "f(a, b" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Argument, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Declaration, text = "y :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    // (the first line's indentation counts too, though no newline comes before it)
    expect_file(t, "    x :: f(a, b\n    y :: 1\n", {
        { depth = 0, kind = ._File, text = "    x :: f(a, b\n    y :: 1\n" },
        { depth = 1, kind = ._Declaration, text = "x :: f(a, b" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Call, text = "f(a, b" },
        { depth = 3, kind = ._Name_Referenced, text = "f" },
        { depth = 3, kind = ._Argument, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Argument, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Declaration, text = "y :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    // and an opener whose closer starts a line indented as deep as its own still matches it
    expect_file(t, "f :: () @do {\n    x := g(\n        a,\n    )\n    y := (1\n}\nz :: 1\n", {
        { depth = 0, kind = ._File, text = "f :: () @do {\n    x := g(\n        a,\n    )\n    y := (1\n}\nz :: 1\n" },
        { depth = 1, kind = ._Declaration, text = "f :: () @do {\n    x := g(\n        a,\n    )\n    y := (1\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "() @do {\n    x := g(\n        a,\n    )\n    y := (1\n}" },
        { depth = 3, kind = ._Signature, text = "()" },
        { depth = 3, kind = ._Body, text = "@do {\n    x := g(\n        a,\n    )\n    y := (1\n}" },
        { depth = 4, kind = ._Declaration, text = "x := g(\n        a,\n    )" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Call, text = "g(\n        a,\n    )" },
        { depth = 6, kind = ._Name_Referenced, text = "g" },
        { depth = 6, kind = ._Argument, text = "a" },
        { depth = 7, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Declaration, text = "y := (1" },
        { depth = 5, kind = ._Name_Declared, text = "y" },
        { depth = 5, kind = ._Group, text = "(1" },
        { depth = 6, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Declaration, text = "z :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "z" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    }, { { message = "`(` has no closing `)`", at = "(" } })

    // even when the lines inside it are indented no deeper than its own
    expect_file(t, "f :: () @do {\n    x :: 1\n\ng :: {\n1,\n2\n}\n", {
        { depth = 0, kind = ._File, text = "f :: () @do {\n    x :: 1\n\ng :: {\n1,\n2\n}\n" },
        { depth = 1, kind = ._Declaration, text = "f :: () @do {\n    x :: 1" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "() @do {\n    x :: 1" },
        { depth = 3, kind = ._Signature, text = "()" },
        { depth = 3, kind = ._Body, text = "@do {\n    x :: 1" },
        { depth = 4, kind = ._Declaration, text = "x :: 1" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Literal_Number, text = "1" },
        { depth = 1, kind = ._Declaration, text = "g :: {\n1,\n2\n}" },
        { depth = 2, kind = ._Name_Declared, text = "g" },
        { depth = 2, kind = ._Literal_Brace, text = "{\n1,\n2\n}" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "1" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Unsettled_BraceListItem, text = "2" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
    }, { { message = "`{` has no closing `}`", at = "{" } })

    // without a closer, a list ends at the first token that can't continue it (where the closer most likely belongs),
    // so what follows on the line still parses
    expect_file(t, "square :: (x : I32 -> I32 @do {\n    @return x * x\n}\n", {
        { depth = 0, kind = ._File, text = "square :: (x : I32 -> I32 @do {\n    @return x * x\n}\n" },
        { depth = 1, kind = ._Declaration, text = "square :: (x : I32 -> I32 @do {\n    @return x * x\n}" },
        { depth = 2, kind = ._Name_Declared, text = "square" },
        { depth = 2, kind = ._Literal_Procedure, text = "(x : I32 -> I32 @do {\n    @return x * x\n}" },
        { depth = 3, kind = ._Signature, text = "(x : I32 -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return x * x\n}" },
        { depth = 4, kind = ._Return, text = "@return x * x" },
        { depth = 5, kind = ._Operation_Binary_Arithmetic, text = "x * x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected `,` or `)`, found `->`", at = "->" } })

    expect_expression(t, "@if done(s @do { @break }", {
        { depth = 0, kind = ._File, text = "@if done(s @do { @break }" },
        { depth = 1, kind = ._If, text = "@if done(s @do { @break }" },
        { depth = 2, kind = ._Branch_If, text = "@if done(s @do { @break }" },
        { depth = 3, kind = ._Call, text = "done(s" },
        { depth = 4, kind = ._Name_Referenced, text = "done" },
        { depth = 4, kind = ._Argument, text = "s" },
        { depth = 5, kind = ._Name_Referenced, text = "s" },
        { depth = 3, kind = ._Body, text = "@do { @break }" },
        { depth = 4, kind = ._Break, text = "@break" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected `,` or `)`, found `@do`", at = "@do" } })
}
