package zen0__tests__parser

import "core:testing"

@(test)
test_parse_while :: proc(t: ^testing.T) {
    expect_expression(t, "@while a @do { b }", {
        { depth = 0, kind = ._File, text = "@while a @do { b }" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@while a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }", {
        { depth = 0, kind = ._File, text = "@while a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Branch_If, text = "@elif c @do { d }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
        { depth = 2, kind = ._Branch_If, text = "@elif e @do { f }" },
        { depth = 3, kind = ._Name_Referenced, text = "e" },
        { depth = 3, kind = ._Body, text = "@do { f }" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Branch_If, text = "@else @do { g }" },
        { depth = 3, kind = ._Body, text = "@do { g }" },
        { depth = 4, kind = ._Name_Referenced, text = "g" },
    })

    // the tail follows the `@if` chain's newline rules
    expect_expression(t, "@while a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}", {
        { depth = 0, kind = ._File, text = "@while a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do {\n    b\n}" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do {\n    b\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Branch_If, text = "@elif c @do {\n    d\n}" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do {\n    d\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
        { depth = 2, kind = ._Branch_If, text = "@else @do {\n    e\n}" },
        { depth = 3, kind = ._Body, text = "@do {\n    e\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "e" },
    })

    // a blank line ends the loop's tail (here, the `@else` then begins a line of its own)
    expect_expression(t, "@block {\n    @while a @do { b }\n\n    @else @do { c }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @while a @do { b }\n\n    @else @do { c }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @while a @do { b }\n\n    @else @do { c }\n}" },
        { depth = 2, kind = ._Loop_While, text = "@while a @do { b }" },
        { depth = 3, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Error, text = "@else @do { c }" },
    }, { { message = "expected an expression, found `@else`", at = "@else" } })

    // as in an `@if`, a type in the condition is not constructed from the body
    expect_expression(t, "@while A @do { b }", {
        { depth = 0, kind = ._File, text = "@while A @do { b }" },
        { depth = 1, kind = ._Loop_While, text = "@while A @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@while A @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "A" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // a block is an expression, so it can be a condition
    expect_expression(t, "@while @block { a } @do { b }", {
        { depth = 0, kind = ._File, text = "@while @block { a } @do { b }" },
        { depth = 1, kind = ._Loop_While, text = "@while @block { a } @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@while @block { a } @do { b }" },
        { depth = 3, kind = ._Block, text = "@block { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // the condition can continue on the next line, and the `@do` can follow on a line of its own
    expect_expression(t, "@while a\n    @and b\n@do { c }", {
        { depth = 0, kind = ._File, text = "@while a\n    @and b\n@do { c }" },
        { depth = 1, kind = ._Loop_While, text = "@while a\n    @and b\n@do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@while a\n    @and b\n@do { c }" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "a\n    @and b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@while a\n@do { b }", {
        { depth = 0, kind = ._File, text = "@while a\n@do { b }" },
        { depth = 1, kind = ._Loop_While, text = "@while a\n@do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@while a\n@do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@while (a\n@and b) @do { c }", {
        { depth = 0, kind = ._File, text = "@while (a\n@and b) @do { c }" },
        { depth = 1, kind = ._Loop_While, text = "@while (a\n@and b) @do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@while (a\n@and b) @do { c }" },
        { depth = 3, kind = ._Group, text = "(a\n@and b)" },
        { depth = 4, kind = ._Operation_Binary_Logic, text = "a\n@and b" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    // a loop is a value, given by a `@give` in its body or its tail (whether it is used is the checker's business)
    expect_expression(t, "@block { x := @while a @do { @give 1 } @else @do { @give 0 } }", {
        { depth = 0, kind = ._File, text = "@block { x := @while a @do { @give 1 } @else @do { @give 0 } }" },
        { depth = 1, kind = ._Block, text = "@block { x := @while a @do { @give 1 } @else @do { @give 0 } }" },
        { depth = 2, kind = ._Declaration, text = "x := @while a @do { @give 1 } @else @do { @give 0 }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Loop_While, text = "@while a @do { @give 1 } @else @do { @give 0 }" },
        { depth = 4, kind = ._Branch_If, text = "@while a @do { @give 1 }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Body, text = "@do { @give 1 }" },
        { depth = 6, kind = ._Give, text = "@give 1" },
        { depth = 7, kind = ._Literal_Number, text = "1" },
        { depth = 4, kind = ._Branch_If, text = "@else @do { @give 0 }" },
        { depth = 5, kind = ._Body, text = "@do { @give 0 }" },
        { depth = 6, kind = ._Give, text = "@give 0" },
        { depth = 7, kind = ._Literal_Number, text = "0" },
    })

    expect_expression(t, "f(@while a @do { @give 1 } @else @do { @give 0 })", {
        { depth = 0, kind = ._File, text = "f(@while a @do { @give 1 } @else @do { @give 0 })" },
        { depth = 1, kind = ._Call, text = "f(@while a @do { @give 1 } @else @do { @give 0 })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@while a @do { @give 1 } @else @do { @give 0 }" },
        { depth = 3, kind = ._Loop_While, text = "@while a @do { @give 1 } @else @do { @give 0 }" },
        { depth = 4, kind = ._Branch_If, text = "@while a @do { @give 1 }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Body, text = "@do { @give 1 }" },
        { depth = 6, kind = ._Give, text = "@give 1" },
        { depth = 7, kind = ._Literal_Number, text = "1" },
        { depth = 4, kind = ._Branch_If, text = "@else @do { @give 0 }" },
        { depth = 5, kind = ._Body, text = "@do { @give 0 }" },
        { depth = 6, kind = ._Give, text = "@give 0" },
        { depth = 7, kind = ._Literal_Number, text = "0" },
    })

    // a label goes before the `@while`, on its line or the one above
    expect_expression(t, "$_l @while a @do { @break $_l }", {
        { depth = 0, kind = ._File, text = "$_l @while a @do { @break $_l }" },
        { depth = 1, kind = ._Loop_While, text = "$_l @while a @do { @break $_l }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { @break $_l }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { @break $_l }" },
        { depth = 4, kind = ._Break, text = "@break $_l" },
        { depth = 5, kind = ._Label_Referenced, text = "$_l" },
    })

    expect_expression(t, "$_l\n@while a @do { b }", {
        { depth = 0, kind = ._File, text = "$_l\n@while a @do { b }" },
        { depth = 1, kind = ._Loop_While, text = "$_l\n@while a @do { b }" },
        { depth = 2, kind = ._Label_Declared, text = "$_l" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@while a @do {\n    @if b @do { @continue }\n    @break\n}", {
        { depth = 0, kind = ._File, text = "@while a @do {\n    @if b @do { @continue }\n    @break\n}" },
        { depth = 1, kind = ._Loop_While, text = "@while a @do {\n    @if b @do { @continue }\n    @break\n}" },
        { depth = 2, kind = ._Branch_If, text = "@while a @do {\n    @if b @do { @continue }\n    @break\n}" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do {\n    @if b @do { @continue }\n    @break\n}" },
        { depth = 4, kind = ._If, text = "@if b @do { @continue }" },
        { depth = 5, kind = ._Branch_If, text = "@if b @do { @continue }" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 6, kind = ._Body, text = "@do { @continue }" },
        { depth = 7, kind = ._Continue, text = "@continue" },
        { depth = 4, kind = ._Break, text = "@break" },
    })

    expect_expression(t, "@loop @do { @while a @do { @break } }", {
        { depth = 0, kind = ._File, text = "@loop @do { @while a @do { @break } }" },
        { depth = 1, kind = ._Loop_Bare, text = "@loop @do { @while a @do { @break } }" },
        { depth = 2, kind = ._Body, text = "@do { @while a @do { @break } }" },
        { depth = 3, kind = ._Loop_While, text = "@while a @do { @break }" },
        { depth = 4, kind = ._Branch_If, text = "@while a @do { @break }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Body, text = "@do { @break }" },
        { depth = 6, kind = ._Break, text = "@break" },
    })
}
