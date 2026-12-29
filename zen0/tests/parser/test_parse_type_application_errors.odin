package zen0__tests__parser

import "core:testing"

@(test)
test_parse_type_application_errors :: proc(t: ^testing.T) {
    // a missing `]`
    expect_expression(t, "Slice[I32", {
        { depth = 0, kind = ._File, text = "Slice[I32" },
        { depth = 1, kind = ._TypeApplication, text = "Slice[I32" },
        { depth = 2, kind = ._Name_Referenced, text = "Slice" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected `]`, found the end of the file", at = "" } })

    // recovery stops at the enclosing `}` when the `]` is missing, so the block still closes
    expect_expression(t, "@block {\n    x : Slice[I32\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    x : Slice[I32\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    x : Slice[I32\n}" },
        { depth = 2, kind = ._Declaration, text = "x : Slice[I32" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._TypeAnnotation, text = "Slice[I32" },
        { depth = 4, kind = ._TypeApplication, text = "Slice[I32" },
        { depth = 5, kind = ._Name_Referenced, text = "Slice" },
        { depth = 5, kind = ._Argument, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected `]`, found `}`", at = "}" } })

    expect_expression(t, "(Slice[I32)", {
        { depth = 0, kind = ._File, text = "(Slice[I32)" },
        { depth = 1, kind = ._Group, text = "(Slice[I32)" },
        { depth = 2, kind = ._TypeApplication, text = "Slice[I32" },
        { depth = 3, kind = ._Name_Referenced, text = "Slice" },
        { depth = 3, kind = ._Argument, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected `]`, found `)`", at = ")" } })

    // a missing comma between arguments
    expect_expression(t, "Map[1 2]", {
        { depth = 0, kind = ._File, text = "Map[1 2]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[1 2]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "1" },
        { depth = 3, kind = ._Literal_Number, text = "1" },
        { depth = 2, kind = ._Error, text = "2" },
    }, { { message = "expected `,` or `]`, found `2`", at = "2" } })

    // a missing argument
    expect_expression(t, "Map[, I32]", {
        { depth = 0, kind = ._File, text = "Map[, I32]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[, I32]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected an expression, found `,`", at = "," } })

    expect_expression(t, "Map[Str,, I32]", {
        { depth = 0, kind = ._File, text = "Map[Str,, I32]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[Str,, I32]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected an expression, found `,`", at = "," } })

    // a positional argument after a named one is reported (and still parsed)
    expect_expression(t, "Map[key = Str, I32]", {
        { depth = 0, kind = ._File, text = "Map[key = Str, I32]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[key = Str, I32]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "key = Str" },
        { depth = 3, kind = ._Name_Referenced, text = "key" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "a positional argument can't follow a named one", at = "I32" } })

    // a `[` after a value is not an application (indexing is not parsed yet), so it is left over
    expect_file(t, "first := xs[0]", {
        { depth = 0, kind = ._File, text = "first := xs[0]" },
        { depth = 1, kind = ._Declaration, text = "first := xs" },
        { depth = 2, kind = ._Name_Declared, text = "first" },
        { depth = 2, kind = ._Name_Referenced, text = "xs" },
        { depth = 1, kind = ._Error, text = "[0]" },
    }, { { message = "expected a newline, found `[`", at = "[" } })

    // and a `[` on the next line does not apply the type before it
    expect_file(t, "x : Slice\n[I32]", {
        { depth = 0, kind = ._File, text = "x : Slice\n[I32]" },
        { depth = 1, kind = ._Declaration, text = "x : Slice" },
        { depth = 2, kind = ._Name_Declared, text = "x" },
        { depth = 2, kind = ._TypeAnnotation, text = "Slice" },
        { depth = 3, kind = ._Name_Referenced, text = "Slice" },
        { depth = 1, kind = ._Error, text = "[I32]" },
    }, { { message = "expected a declaration, found `[`", at = "[" } })
}
