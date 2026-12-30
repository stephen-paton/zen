package zen0__tests__parser

import "core:testing"

@(test)
test_parse_if :: proc(t: ^testing.T) {
    expect_expression(t, "@if a @do { b }", {
        { depth = 0, kind = ._File, text = "@if a @do { b }" },
        { depth = 1, kind = ._If, text = "@if a @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "@if a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }", {
        { depth = 0, kind = ._File, text = "@if a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }" },
        { depth = 1, kind = ._If, text = "@if a @do { b } @elif c @do { d } @elif e @do { f } @else @do { g }" },
        { depth = 2, kind = ._Branch_If, text = "@if a @do { b }" },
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

    // newlines before an `@elif` or `@else` mean nothing
    expect_expression(t, "@if a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}", {
        { depth = 0, kind = ._File, text = "@if a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}" },
        { depth = 1, kind = ._If, text = "@if a @do {\n    b\n}\n@elif c @do {\n    d\n}\n@else @do {\n    e\n}" },
        { depth = 2, kind = ._Branch_If, text = "@if a @do {\n    b\n}" },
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

    // unless a blank line lies among them, which ends the chain (so the `@else` starts a line of its own)
    expect_expression(t, "@block {\n    @if a @do { b }\n\n    @else @do { c }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @if a @do { b }\n\n    @else @do { c }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @if a @do { b }\n\n    @else @do { c }\n}" },
        { depth = 2, kind = ._If, text = "@if a @do { b }" },
        { depth = 3, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Error, text = "@else @do { c }" },
    }, { { message = "expected an expression, found `@else`", at = "@else" } })

    // `@do` never begins a value, so a type in a condition is not constructed from the body
    expect_expression(t, "@if A @do { b }", {
        { depth = 0, kind = ._File, text = "@if A @do { b }" },
        { depth = 1, kind = ._If, text = "@if A @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if A @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "A" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // nor is the value of a construction
    expect_expression(t, "@if A B @do { c }", {
        { depth = 0, kind = ._File, text = "@if A B @do { c }" },
        { depth = 1, kind = ._If, text = "@if A B @do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@if A B @do { c }" },
        { depth = 3, kind = ._Construction, text = "A B" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 4, kind = ._Name_Referenced, text = "B" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    // a brace literal in a condition can hold a construction from a block
    expect_expression(t, "@if A { B @block { c } } @do { d }", {
        { depth = 0, kind = ._File, text = "@if A { B @block { c } } @do { d }" },
        { depth = 1, kind = ._If, text = "@if A { B @block { c } } @do { d }" },
        { depth = 2, kind = ._Branch_If, text = "@if A { B @block { c } } @do { d }" },
        { depth = 3, kind = ._Construction, text = "A { B @block { c } }" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 4, kind = ._Literal_Brace, text = "{ B @block { c } }" },
        { depth = 5, kind = ._Unsettled_BraceListItem, text = "B @block { c }" },
        { depth = 6, kind = ._Construction, text = "B @block { c }" },
        { depth = 7, kind = ._Name_Referenced, text = "B" },
        { depth = 7, kind = ._Block, text = "@block { c }" },
        { depth = 8, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    // a block is an expression, so it can be a condition
    expect_expression(t, "@if @block { a } @do { b }", {
        { depth = 0, kind = ._File, text = "@if @block { a } @do { b }" },
        { depth = 1, kind = ._If, text = "@if @block { a } @do { b }" },
        { depth = 2, kind = ._Branch_If, text = "@if @block { a } @do { b }" },
        { depth = 3, kind = ._Block, text = "@block { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // a type in a condition can be constructed from a block
    expect_expression(t, "@if A @block { b } @do { c }", {
        { depth = 0, kind = ._File, text = "@if A @block { b } @do { c }" },
        { depth = 1, kind = ._If, text = "@if A @block { b } @do { c }" },
        { depth = 2, kind = ._Branch_If, text = "@if A @block { b } @do { c }" },
        { depth = 3, kind = ._Construction, text = "A @block { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 4, kind = ._Block, text = "@block { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Body, text = "@do { c }" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@if A @block { b } == c @do { d }", {
        { depth = 0, kind = ._File, text = "@if A @block { b } == c @do { d }" },
        { depth = 1, kind = ._If, text = "@if A @block { b } == c @do { d }" },
        { depth = 2, kind = ._Branch_If, text = "@if A @block { b } == c @do { d }" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "A @block { b } == c" },
        { depth = 4, kind = ._Construction, text = "A @block { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "A" },
        { depth = 5, kind = ._Block, text = "@block { b }" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    // an `@if` is an expression, so it can be constructed from
    expect_file(t, "x :: U8 @if a @do { b } @else @do { c }", {
        { depth = 0, kind = ._File, text = "x :: U8 @if a @do { b } @else @do { c }" },
        { depth = 1, kind = ._Declaration, text = "x :: U8 @if a @do { b } @else @do { c }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._Construction, text = "U8 @if a @do { b } @else @do { c }" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
        { depth = 3, kind = ._If, text = "@if a @do { b } @else @do { c }" },
        { depth = 4, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 5, kind = ._Body, text = "@do { b }" },
        { depth = 6, kind = ._Name_Referenced, text = "b" },
        { depth = 4, kind = ._Branch_If, text = "@else @do { c }" },
        { depth = 5, kind = ._Body, text = "@do { c }" },
        { depth = 6, kind = ._Name_Referenced, text = "c" },
    })

    // the newlines after a chain are not part of it
    expect_file(t, "x :: @if a @do { b }\n\ny :: c", {
        { depth = 0, kind = ._File, text = "x :: @if a @do { b }\n\ny :: c" },
        { depth = 1, kind = ._Declaration, text = "x :: @if a @do { b }" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._If, text = "@if a @do { b }" },
        { depth = 3, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 1, kind = ._Declaration, text = "y :: c" },
        { depth = 2, kind = ._Name_Declared, text = "y" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    // a chain as a line of a block, with the next line after it
    expect_expression(t, "@block {\n    @if a @do { b }\n    @else @do { c }\n    d\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @if a @do { b }\n    @else @do { c }\n    d\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @if a @do { b }\n    @else @do { c }\n    d\n}" },
        { depth = 2, kind = ._If, text = "@if a @do { b }\n    @else @do { c }" },
        { depth = 3, kind = ._Branch_If, text = "@if a @do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Body, text = "@do { b }" },
        { depth = 5, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Branch_If, text = "@else @do { c }" },
        { depth = 4, kind = ._Body, text = "@do { c }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
        { depth = 2, kind = ._Name_Referenced, text = "d" },
    })
}
