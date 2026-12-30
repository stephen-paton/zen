package zen0__tests__parser

import "core:testing"

@(test)
test_parse_for :: proc(t: ^testing.T) {
    // a `@for`'s repeating arm is a `_Branch_For` (its names, then its sources, then its body)
    expect_expression(t, "@for x @in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // sources walked side by side, one name for each
    expect_expression(t, "@for pos, vel @in positions, velocities @do { a }", {
        { depth = 0, kind = ._File, text = "@for pos, vel @in positions, velocities @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for pos, vel @in positions, velocities @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for pos, vel @in positions, velocities @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "pos" },
        { depth = 3, kind = ._Name_Declared, text = "vel" },
        { depth = 3, kind = ._Name_Referenced, text = "positions" },
        { depth = 3, kind = ._Name_Referenced, text = "velocities" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // an index comes from a range with no end
    expect_expression(t, "@for name, i @in names, 0.. @do { a }", {
        { depth = 0, kind = ._File, text = "@for name, i @in names, 0.. @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for name, i @in names, 0.. @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for name, i @in names, 0.. @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "name" },
        { depth = 3, kind = ._Name_Declared, text = "i" },
        { depth = 3, kind = ._Name_Referenced, text = "names" },
        { depth = 3, kind = ._Range, text = "0.." },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // a name may have `@mut` before it, and may be `_`
    expect_expression(t, "@for @mut item, _, i @in items, flags, 0.. @do { a }", {
        { depth = 0, kind = ._File, text = "@for @mut item, _, i @in items, flags, 0.. @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for @mut item, _, i @in items, flags, 0.. @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for @mut item, _, i @in items, flags, 0.. @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "item" },
        { depth = 3, kind = ._Discard, text = "_" },
        { depth = 3, kind = ._Name_Declared, text = "i" },
        { depth = 3, kind = ._Name_Referenced, text = "items" },
        { depth = 3, kind = ._Name_Referenced, text = "flags" },
        { depth = 3, kind = ._Range, text = "0.." },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@for _ @in 0..<3 @do { a }", {
        { depth = 0, kind = ._File, text = "@for _ @in 0..<3 @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for _ @in 0..<3 @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for _ @in 0..<3 @do { a }" },
        { depth = 3, kind = ._Discard, text = "_" },
        { depth = 3, kind = ._Range, text = "0..<3" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Literal_Number, text = "3" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // a name is any identifier (what it may name is left to the checker)
    expect_expression(t, "@for T @in types @do { a }", {
        { depth = 0, kind = ._File, text = "@for T @in types @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for T @in types @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for T @in types @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "T" },
        { depth = 3, kind = ._Name_Referenced, text = "types" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // a source is any expression
    expect_expression(t, "@for x @in f(y).z, 0..<n + 1 @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in f(y).z, 0..<n + 1 @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in f(y).z, 0..<n + 1 @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in f(y).z, 0..<n + 1 @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._MemberAccess, text = "f(y).z" },
        { depth = 4, kind = ._Call, text = "f(y)" },
        { depth = 5, kind = ._Name_Referenced, text = "f" },
        { depth = 5, kind = ._Argument, text = "y" },
        { depth = 6, kind = ._Name_Referenced, text = "y" },
        { depth = 4, kind = ._Name_Referenced, text = "z" },
        { depth = 3, kind = ._Range, text = "0..<n + 1" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Operation_Binary_Arithmetic, text = "n + 1" },
        { depth = 5, kind = ._Name_Referenced, text = "n" },
        { depth = 5, kind = ._Literal_Number, text = "1" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@for x @in @block { a } @do { b }", {
        { depth = 0, kind = ._File, text = "@for x @in @block { a } @do { b }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in @block { a } @do { b }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in @block { a } @do { b }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Block, text = "@block { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // as in a condition, a type before the `@do` is not constructed from the body
    expect_expression(t, "@for x @in T @do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in T @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in T @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in T @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "T" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // its tail is an `@if` chain's tail
    expect_expression(t, "@for x @in xs @do { a } @elif c @do { b } @else @do { d }", {
        { depth = 0, kind = ._File, text = "@for x @in xs @do { a } @elif c @do { b } @else @do { d }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs @do { a } @elif c @do { b } @else @do { d }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Branch_If, text = "@elif c @do { b }" },
        { depth = 3, kind = ._Name_Referenced, text = "c" },
        { depth = 3, kind = ._Body, text = "@do { b }" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
        { depth = 2, kind = ._Branch_If, text = "@else @do { d }" },
        { depth = 3, kind = ._Body, text = "@do { d }" },
        { depth = 4, kind = ._Name_Referenced, text = "d" },
    })

    expect_expression(t, "@for x @in xs @do {\n    a\n}\n@else @do {\n    b\n}", {
        { depth = 0, kind = ._File, text = "@for x @in xs @do {\n    a\n}\n@else @do {\n    b\n}" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs @do {\n    a\n}\n@else @do {\n    b\n}" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs @do {\n    a\n}" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do {\n    a\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Branch_If, text = "@else @do {\n    b\n}" },
        { depth = 3, kind = ._Body, text = "@do {\n    b\n}" },
        { depth = 4, kind = ._Name_Referenced, text = "b" },
    })

    // with a label before the `@for`
    expect_expression(t, "$_scan @for x @in xs @do { @break $_scan }", {
        { depth = 0, kind = ._File, text = "$_scan @for x @in xs @do { @break $_scan }" },
        { depth = 1, kind = ._Loop_For, text = "$_scan @for x @in xs @do { @break $_scan }" },
        { depth = 2, kind = ._Label_Declared, text = "$_scan" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs @do { @break $_scan }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { @break $_scan }" },
        { depth = 4, kind = ._Break, text = "@break $_scan" },
        { depth = 5, kind = ._Label_Referenced, text = "$_scan" },
    })

    expect_expression(t, "$_scan\n@for x @in xs @do { @continue $_scan }", {
        { depth = 0, kind = ._File, text = "$_scan\n@for x @in xs @do { @continue $_scan }" },
        { depth = 1, kind = ._Loop_For, text = "$_scan\n@for x @in xs @do { @continue $_scan }" },
        { depth = 2, kind = ._Label_Declared, text = "$_scan" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs @do { @continue $_scan }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { @continue $_scan }" },
        { depth = 4, kind = ._Continue, text = "@continue $_scan" },
        { depth = 5, kind = ._Label_Referenced, text = "$_scan" },
    })

    // its value can be used
    expect_file(t, "first :: @for x @in xs @do { @give x } @else @do { @give 0 }", {
        { depth = 0, kind = ._File, text = "first :: @for x @in xs @do { @give x } @else @do { @give 0 }" },
        { depth = 1, kind = ._Declaration, text = "first :: @for x @in xs @do { @give x } @else @do { @give 0 }" },
        { depth = 2, kind = ._Name_Declared, text = "first" },
        { depth = 2, kind = ._Loop_For, text = "@for x @in xs @do { @give x } @else @do { @give 0 }" },
        { depth = 3, kind = ._Branch_For, text = "@for x @in xs @do { @give x }" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 4, kind = ._Body, text = "@do { @give x }" },
        { depth = 5, kind = ._Give, text = "@give x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
        { depth = 3, kind = ._Branch_If, text = "@else @do { @give 0 }" },
        { depth = 4, kind = ._Body, text = "@do { @give 0 }" },
        { depth = 5, kind = ._Give, text = "@give 0" },
        { depth = 6, kind = ._Literal_Number, text = "0" },
    })

    // as a whole line, an argument or a list item
    expect_expression(t, "@block {\n    @for x @in xs @do { a }\n    b\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @for x @in xs @do { a }\n    b\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @for x @in xs @do { a }\n    b\n}" },
        { depth = 2, kind = ._Loop_For, text = "@for x @in xs @do { a }" },
        { depth = 3, kind = ._Branch_For, text = "@for x @in xs @do { a }" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 4, kind = ._Body, text = "@do { a }" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    expect_expression(t, "f(@for x @in xs @do { a })", {
        { depth = 0, kind = ._File, text = "f(@for x @in xs @do { a })" },
        { depth = 1, kind = ._Call, text = "f(@for x @in xs @do { a })" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "@for x @in xs @do { a }" },
        { depth = 3, kind = ._Loop_For, text = "@for x @in xs @do { a }" },
        { depth = 4, kind = ._Branch_For, text = "@for x @in xs @do { a }" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "xs" },
        { depth = 5, kind = ._Body, text = "@do { a }" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "{ @for x @in xs @do { a } }", {
        { depth = 0, kind = ._File, text = "{ @for x @in xs @do { a } }" },
        { depth = 1, kind = ._Literal_Brace, text = "{ @for x @in xs @do { a } }" },
        { depth = 2, kind = ._Unsettled_BraceListItem, text = "@for x @in xs @do { a }" },
        { depth = 3, kind = ._Loop_For, text = "@for x @in xs @do { a }" },
        { depth = 4, kind = ._Branch_For, text = "@for x @in xs @do { a }" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._Name_Referenced, text = "xs" },
        { depth = 5, kind = ._Body, text = "@do { a }" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
    })

    // the `@in` may begin the line after the names, and the `@do` the line after the sources
    expect_expression(t, "@for position, velocity\n    @in positions, velocities @do { a }", {
        { depth = 0, kind = ._File, text = "@for position, velocity\n    @in positions, velocities @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for position, velocity\n    @in positions, velocities @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for position, velocity\n    @in positions, velocities @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "position" },
        { depth = 3, kind = ._Name_Declared, text = "velocity" },
        { depth = 3, kind = ._Name_Referenced, text = "positions" },
        { depth = 3, kind = ._Name_Referenced, text = "velocities" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@for x @in xs\n@do { a }", {
        { depth = 0, kind = ._File, text = "@for x @in xs\n@do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x @in xs\n@do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x @in xs\n@do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    expect_expression(t, "@for x\n@in xs\n@do { a }", {
        { depth = 0, kind = ._File, text = "@for x\n@in xs\n@do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x\n@in xs\n@do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x\n@in xs\n@do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // comment lines between them included
    expect_expression(t, "@for x\n|- note\n@in xs @do { a }", {
        { depth = 0, kind = ._File, text = "@for x\n|- note\n@in xs @do { a }" },
        { depth = 1, kind = ._Loop_For, text = "@for x\n|- note\n@in xs @do { a }" },
        { depth = 2, kind = ._Branch_For, text = "@for x\n|- note\n@in xs @do { a }" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 3, kind = ._Body, text = "@do { a }" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
    })

    // a line starting with `,` continues the header
    expect_expression(t, "@block {\n    @for a\n        , b @in xs, ys @do { c }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @for a\n        , b @in xs, ys @do { c }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @for a\n        , b @in xs, ys @do { c }\n}" },
        { depth = 2, kind = ._Loop_For, text = "@for a\n        , b @in xs, ys @do { c }" },
        { depth = 3, kind = ._Branch_For, text = "@for a\n        , b @in xs, ys @do { c }" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._Name_Declared, text = "b" },
        { depth = 4, kind = ._Name_Referenced, text = "xs" },
        { depth = 4, kind = ._Name_Referenced, text = "ys" },
        { depth = 4, kind = ._Body, text = "@do { c }" },
        { depth = 5, kind = ._Name_Referenced, text = "c" },
    })
}
