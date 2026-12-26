package zen0__tests__parser

import "core:testing"

@(test)
test_parse_if_errors :: proc(t: ^testing.T) {
    expect_expression(t, "@if a", {
        { depth = 0, kind = ._File, text = "@if a" },
        { depth = 1, kind = ._If, text = "@if a" },
        { depth = 2, kind = ._IfBranch, text = "@if a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do` or a label, found the end of the file", at = "" } })

    // anything between the condition and `@do` is wrapped, and the block still parses
    expect_expression(t, "@if a b @do { c }", {
        { depth = 0, kind = ._File, text = "@if a b @do { c }" },
        { depth = 1, kind = ._If, text = "@if a b @do { c }" },
        { depth = 2, kind = ._IfBranch, text = "@if a b @do { c }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Error, text = "b" },
        { depth = 3, kind = ._Block, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do` or a label, found `b`", at = "b" } })

    // a bad condition reports once
    expect_expression(t, "@if : x @do { a }", {
        { depth = 0, kind = ._File, text = "@if : x @do { a }" },
        { depth = 1, kind = ._If, text = "@if : x @do { a }" },
        { depth = 2, kind = ._IfBranch, text = "@if : x @do { a }" },
        { depth = 3, kind = ._Error, text = ": x" },
        { depth = 3, kind = ._Block, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `:`", at = ":" } })

    // there is no `@else @if` (that is `@elif`)
    expect_expression(t, "@if a @do { b } @else @if c @do { d }", {
        { depth = 0, kind = ._File, text = "@if a @do { b } @else @if c @do { d }" },
        { depth = 1, kind = ._If, text = "@if a @do { b } @else @if c @do { d }" },
        { depth = 2, kind = ._IfBranch, text = "@if a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Block, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._IfBranch, text = "@else @if c @do { d }" },
        { depth = 3, kind = ._Error, text = "@if c" },
        { depth = 3, kind = ._Block, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected `@do` or a label, found `@if`", at = "@if" } })

    // nothing follows an `@else`
    expect_expression(t, "@do { @if a @do { b } @else @do { c } @else @do { d } }", {
        { depth = 0, kind = ._File, text = "@do { @if a @do { b } @else @do { c } @else @do { d } }" },
        { depth = 1, kind = ._Block, text = "@do { @if a @do { b } @else @do { c } @else @do { d } }" },
        { depth = 2, kind = ._If, text = "@if a @do { b } @else @do { c }" },
        { depth = 3, kind = ._IfBranch, text = "@if a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Block, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._IfBranch, text = "@else @do { c }" },
        { depth = 4, kind = ._Block, text = "@do { c }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Error, text = "@else @do { d }" },
    }, { { message = "expected a newline, found `@else`", at = "@else" } })

    // an `@elif` cannot begin a line
    expect_expression(t, "@do { @elif a @do { b } }", {
        { depth = 0, kind = ._File, text = "@do { @elif a @do { b } }" },
        { depth = 1, kind = ._Block, text = "@do { @elif a @do { b } }" },
        { depth = 2, kind = ._Error, text = "@elif a @do { b }" },
    }, { { message = "expected an expression, found `@elif`", at = "@elif" } })
}
