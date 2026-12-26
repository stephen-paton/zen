package zen0__tests__parser

import "core:testing"

@(test)
test_parse_assignment_compound :: proc(t: ^testing.T) {
    // every compound operator makes a compound assignment, and a bare `_` target is a discard, as in `_ = value`
    expect_expression(t, "@block {\n    x += 1\n    hash *%= 31\n    level -|= damage\n    cell //= 2\n    _ += 1\n    a.b **= c + d\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x += 1\n    hash *%= 31\n    level -|= damage\n    cell //= 2\n    _ += 1\n    a.b **= c + d\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x += 1\n    hash *%= 31\n    level -|= damage\n    cell //= 2\n    _ += 1\n    a.b **= c + d\n}" },
        { depth = 2, kind = ._Assignment_Compound, text = "x += 1" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Assignment_Compound, text = "hash *%= 31" },
        { depth = 3, kind = ._Name_Referenced, text = "hash" },
        { depth = 3, kind = ._Literal_Number, text = "31" },
        { depth = 2, kind = ._Assignment_Compound, text = "level -|= damage" },
        { depth = 3, kind = ._Name_Referenced, text = "level" },
        { depth = 3, kind = ._Name_Referenced, text = "damage" },
        { depth = 2, kind = ._Assignment_Compound, text = "cell //= 2" },
        { depth = 3, kind = ._Name_Referenced, text = "cell" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Assignment_Compound, text = "_ += 1" },
        { depth = 3, kind = ._Discard, text = "_" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Assignment_Compound, text = "a.b **= c + d" },
        { depth = 3, kind = ._MemberAccess, text = "a.b" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "c + d" },
        { depth = 4, kind = ._Name_Referenced, text = "c" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "@block { x += }", {
        { depth = 0, kind = ._File, text = "@block { x += }" },
        { depth = 1, kind = ._Block, text = "@block { x += }" },
        { depth = 2, kind = ._Assignment_Compound, text = "x +=" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    }, { { message = "expected an expression, found `}`", at = "}" } })

    // an assignment's target is any expression, operators included (whether it can be assigned to is decided later)
    expect_expression(t, "@block { x + 1 = y }", {
        { depth = 0, kind = ._File, text = "@block { x + 1 = y }" },
        { depth = 1, kind = ._Block, text = "@block { x + 1 = y }" },
        { depth = 2, kind = ._Assignment, text = "x + 1 = y" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "x + 1" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Name_Referenced, text = "y" },
    })
}
