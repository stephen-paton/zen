package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_parse_expression_errors :: proc(t: ^testing.T) {
    expect_expression(t, ".", {
        { depth = 0, kind = ._File, text = "." },
    }, { parser.Problem_Expected { categories = { ._Expression } } })

    expect_expression(t, "a.", {
        { depth = 0, kind = ._File, text = "a." },
        { depth = 1, kind = ._MemberAccess, text = "a." },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { parser.Problem_Expected { categories = { ._Name } } })

    // a broken member access is not type-shaped, even after a type (so `@` is not consumed as a value)
    expect_expression(t, "A.@", {
        { depth = 0, kind = ._File, text = "A.@" },
        { depth = 1, kind = ._MemberAccess, text = "A." },
        { depth = 2, kind = ._Name_Referenced, text = "A" },
    }, { parser.Problem_Expected { categories = { ._Name } } })

    // spacing never matters, so this is just `A.x`
    expect_expression(t, "A. x", {
        { depth = 0, kind = ._File, text = "A. x" },
        { depth = 1, kind = ._MemberAccess, text = "A. x" },
        { depth = 2, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "a._x", {
        { depth = 0, kind = ._File, text = "a._x" },
        { depth = 1, kind = ._MemberAccess, text = "a." },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
    }, { parser.Problem_Expected { categories = { ._Name } } })
}
