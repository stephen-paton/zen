package zen0__tests__parser

import "core:testing"

@(test)
test_parse_logic :: proc(t: ^testing.T) {
    // `@and` and `@or` bind looser than comparison
    expect_expression(t, "0 <= i < n @and ready", {
        { depth = 0, kind = ._File, text = "0 <= i < n @and ready" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "0 <= i < n @and ready" },
        { depth = 2, kind = ._Operation_Binary_Comparison, text = "0 <= i < n" },
        { depth = 3, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Name_Referenced, text = "i" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Name_Referenced, text = "ready" },
    })

    expect_expression(t, "count < limit @or forced", {
        { depth = 0, kind = ._File, text = "count < limit @or forced" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "count < limit @or forced" },
        { depth = 2, kind = ._Operation_Binary_Comparison, text = "count < limit" },
        { depth = 3, kind = ._Name_Referenced, text = "count" },
        { depth = 3, kind = ._Name_Referenced, text = "limit" },
        { depth = 2, kind = ._Name_Referenced, text = "forced" },
    })

    // `@and` binds tighter than `@or`
    expect_expression(t, "a @or b @and c", {
        { depth = 0, kind = ._File, text = "a @or b @and c" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @or b @and c" },
        { depth = 2, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "b @and c" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "a @and b @or c", {
        { depth = 0, kind = ._File, text = "a @and b @or c" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @and b @or c" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "a @and b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    // both group from the left
    expect_expression(t, "a @and b @and c", {
        { depth = 0, kind = ._File, text = "a @and b @and c" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @and b @and c" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "a @and b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "a @or b @or c", {
        { depth = 0, kind = ._File, text = "a @or b @or c" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "a @or b @or c" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "a @or b" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    // `!` binds tighter than comparison
    expect_expression(t, "!a == b", {
        { depth = 0, kind = ._File, text = "!a == b" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "!a == b" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "!ready @and ok", {
        { depth = 0, kind = ._File, text = "!ready @and ok" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "!ready @and ok" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!ready" },
        { depth = 3, kind = ._Name_Referenced, text = "ready" },
        { depth = 2, kind = ._Name_Referenced, text = "ok" },
    })

    expect_expression(t, "!!done", {
        { depth = 0, kind = ._File, text = "!!done" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!!done" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!done" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
    })

    // `!` applies to all the arithmetic after it
    expect_expression(t, "!x + 2", {
        { depth = 0, kind = ._File, text = "!x + 2" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!x + 2" },
        { depth = 2, kind = ._Operation_Binary_Arithmetic, text = "x + 2" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "!f(x).done", {
        { depth = 0, kind = ._File, text = "!f(x).done" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!f(x).done" },
        { depth = 2, kind = ._MemberAccess, text = "f(x).done" },
        { depth = 3, kind = ._Call, text = "f(x)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
    })

    expect_expression(t, "!T x", {
        { depth = 0, kind = ._File, text = "!T x" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!T x" },
        { depth = 2, kind = ._Construction, text = "T x" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "!f(a) - 1", {
        { depth = 0, kind = ._File, text = "!f(a) - 1" },
        { depth = 1, kind = ._Operation_Prefix_Logic, text = "!f(a) - 1" },
        { depth = 2, kind = ._Unsettled_Operators, text = "f(a) - 1" },
        { depth = 3, kind = ._Call, text = "f(a)" },
        { depth = 4, kind = ._Name_Referenced, text = "f" },
        { depth = 4, kind = ._Argument, text = "a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
    })

    // wherever it appears
    expect_expression(t, "x + !y * z", {
        { depth = 0, kind = ._File, text = "x + !y * z" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "x + !y * z" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!y * z" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "y * z" },
        { depth = 4, kind = ._Name_Referenced, text = "y" },
        { depth = 4, kind = ._Name_Referenced, text = "z" },
    })

    expect_expression(t, "-!a", {
        { depth = 0, kind = ._File, text = "-!a" },
        { depth = 1, kind = ._Operation_Prefix_Arithmetic, text = "-!a" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!a" },
        { depth = 3, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@.I32 !done", {
        { depth = 0, kind = ._File, text = "@.I32 !done" },
        { depth = 1, kind = ._Construction, text = "@.I32 !done" },
        { depth = 2, kind = ._MemberAccess, text = "@.I32" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!done" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
    })

    expect_expression(t, "x == !y", {
        { depth = 0, kind = ._File, text = "x == !y" },
        { depth = 1, kind = ._Operation_Binary_Comparison, text = "x == !y" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Operation_Prefix_Logic, text = "!y" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })

    // a group, an argument, a condition and a value all take logic
    expect_expression(t, "(a @or b) @and c", {
        { depth = 0, kind = ._File, text = "(a @or b) @and c" },
        { depth = 1, kind = ._Operation_Binary_Logic, text = "(a @or b) @and c" },
        { depth = 2, kind = ._Group, text = "(a @or b)" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "a @or b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "f(a @and b, n = !c)", {
        { depth = 0, kind = ._File, text = "f(a @and b, n = !c)" },
        { depth = 1, kind = ._Call, text = "f(a @and b, n = !c)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "a @and b" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "a @and b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Argument, text = "n = !c" },
        { depth = 3, kind = ._Name_Referenced, text = "n" },
        { depth = 3, kind = ._Operation_Prefix_Logic, text = "!c" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
    })

    expect_expression(t, "@if p != nil @and p.ready @do { go() }", {
        { depth = 0, kind = ._File, text = "@if p != nil @and p.ready @do { go() }" },
        { depth = 1, kind = ._If, text = "@if p != nil @and p.ready @do { go() }" },
        { depth = 2, kind = ._Branch_If, text = "@if p != nil @and p.ready @do { go() }" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "p != nil @and p.ready" },
        { depth = 4, kind = ._Operation_Binary_Comparison, text = "p != nil" },
        { depth = 5, kind = ._Name_Referenced, text = "p" },
        { depth = 5, kind = ._Name_Referenced, text = "nil" },
        { depth = 4, kind = ._MemberAccess, text = "p.ready" },
        { depth = 5, kind = ._Name_Referenced, text = "p" },
        { depth = 5, kind = ._Name_Referenced, text = "ready" },
        { depth = 3, kind = ._Body, text = "@do { go() }" },
        { depth = 4, kind = ._Call, text = "go()" },
        { depth = 5, kind = ._Name_Referenced, text = "go" },
    })

    expect_file(t, "ok :: !failed @and count >= 1", {
        { depth = 0, kind = ._File, text = "ok :: !failed @and count >= 1" },
        { depth = 1, kind = ._Declaration, text = "ok :: !failed @and count >= 1" },
        { depth = 2, kind = ._Name_Declared, text = "ok" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "!failed @and count >= 1" },
        { depth = 3, kind = ._Operation_Prefix_Logic, text = "!failed" },
        { depth = 4, kind = ._Name_Referenced, text = "failed" },
        { depth = 3, kind = ._Operation_Binary_Comparison, text = "count >= 1" },
        { depth = 4, kind = ._Name_Referenced, text = "count" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    expect_expression(t, "@block { done = a @or b }", {
        { depth = 0, kind = ._File, text = "@block { done = a @or b }" },
        { depth = 1, kind = ._Block, text = "@block { done = a @or b }" },
        { depth = 2, kind = ._Assignment, text = "done = a @or b" },
        { depth = 3, kind = ._Name_Referenced, text = "done" },
        { depth = 3, kind = ._Operation_Binary_Logic, text = "a @or b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // inside `( )`, logic can run across lines
    expect_expression(t, "(ready\n    @and !failed)", {
        { depth = 0, kind = ._File, text = "(ready\n    @and !failed)" },
        { depth = 1, kind = ._Group, text = "(ready\n    @and !failed)" },
        { depth = 2, kind = ._Operation_Binary_Logic, text = "ready\n    @and !failed" },
        { depth = 3, kind = ._Name_Referenced, text = "ready" },
        { depth = 3, kind = ._Operation_Prefix_Logic, text = "!failed" },
        { depth = 4, kind = ._Name_Referenced, text = "failed" },
    })
}
