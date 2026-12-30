package zen0__tests__parser

import "core:testing"

@(test)
test_parse_while_errors :: proc(t: ^testing.T) {
    // one diagnostic per token, so the missing `@do` (which follows from the missing condition) isn't reported too
    expect_expression(t, "@while", {
        { depth = 0, kind = ._File, text = "@while" },
        { depth = 1, kind = ._Loop_While, text = "@while" },
        { depth = 2, kind = ._Branch_If, text = "@while" },
    }, { { message = "expected an expression, found the end of the file", at = "" } })

    expect_expression(t, "@while a", {
        { depth = 0, kind = ._File, text = "@while a" },
        { depth = 1, kind = ._Loop_While, text = "@while a" },
        { depth = 2, kind = ._Branch_If, text = "@while a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found the end of the file", at = "" } })

    // the `@do` cannot follow a blank line
    expect_expression(t, "@while a\n\n@do { b }", {
        { depth = 0, kind = ._File, text = "@while a\n\n@do { b }" },
        { depth = 1, kind = ._Loop_While, text = "@while a" },
        { depth = 2, kind = ._Branch_If, text = "@while a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected `@do`, found a newline", at = "\n" } })

    // anything between the condition and `@do` is wrapped, and the body still parses
    expect_expression(t, "@while a b @do { c }", {
        { depth = 0, kind = ._File, text = "@while a b @do { c }" },
        { depth = 1, kind = ._Loop_While, text = "@while a b @do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@while a b @do { c }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Error, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    }, { { message = "expected `@do`, found `b`", at = "b" } })

    // a bad condition reports once
    expect_expression(t, "@while : x @do { a }", {
        { depth = 0, kind = ._File, text = "@while : x @do { a }" },
        { depth = 1, kind = ._Loop_While, text = "@while : x @do { a }" },
        { depth = 2, kind = ._Branch_If, text = "@while : x @do { a }" },
        { depth = 3, kind = ._Error, text = ": x" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    }, { { message = "expected an expression, found `:`", at = ":" } })

    // there is no `@else @while` (a loop in the tail goes inside a block)
    expect_expression(t, "@while a @do { b } @else @while c @do { d }", {
        { depth = 0, kind = ._File, text = "@while a @do { b } @else @while c @do { d }" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do { b } @else @while c @do { d }" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Branch_If, text = "@else @while c @do { d }" },
        { depth = 3, kind = ._Error, text = "@while c" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    }, { { message = "expected `@do`, found `@while`", at = "@while" } })

    // nothing follows an `@else`
    expect_expression(t, "@block { @while a @do { b } @else @do { c } @else @do { d } }", {
        { depth = 0, kind = ._File, text = "@block { @while a @do { b } @else @do { c } @else @do { d } }" },
        { depth = 1, kind = ._Block, text = "@block { @while a @do { b } @else @do { c } @else @do { d } }" },
        { depth = 2, kind = ._Loop_While, text = "@while a @do { b } @else @do { c }" },
        { depth = 3, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Branch_If, text = "@else @do { c }" },
        { depth = 4, kind = ._Body, text = "@do { c }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Error, text = "@else @do { d }" },
    }, { { message = "expected a newline, found `@else`", at = "@else" } })

    expect_expression(t, "@while a @do { b } @else", {
        { depth = 0, kind = ._File, text = "@while a @do { b } @else" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do { b } @else" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Branch_If, text = "@else" },
    }, { { message = "expected `@do`, found the end of the file", at = "" } })

    // a label cannot be separated from its `@while` by a blank line
    expect_expression(t, "$_l\n\n@while a @do { b }", {
        { depth = 0, kind = ._File, text = "$_l\n\n@while a @do { b }" },
        { depth = 1, kind = ._Block, text = "$_l" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
    }, { { message = "expected `@block`, `@if`, `@loop`, `@while` or `@for`, found a newline", at = "\n" } })
}
