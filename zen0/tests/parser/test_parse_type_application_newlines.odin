package zen0__tests__parser

import "core:testing"

@(test)
test_parse_type_application_newlines :: proc(t: ^testing.T) {
    // newlines between arguments and around commas mean nothing
    expect_file(t, "big : Map[\n    Str,\n    List[I32],\n] = empty", {
        { depth = 0, kind = ._File, text = "big : Map[\n    Str,\n    List[I32],\n] = empty" },
        { depth = 1, kind = ._Declaration, text = "big : Map[\n    Str,\n    List[I32],\n] = empty" },
        { depth = 2, kind = ._Name_Declared, text = "big" },
        { depth = 2, kind = ._TypeAnnotation, text = "Map[\n    Str,\n    List[I32],\n]" },
        { depth = 3, kind = ._TypeApplication, text = "Map[\n    Str,\n    List[I32],\n]" },
        { depth = 4, kind = ._Name_Referenced, text = "Map" },
        { depth = 4, kind = ._Argument, text = "Str" },
        { depth = 5, kind = ._Name_Referenced, text = "Str" },
        { depth = 4, kind = ._Argument, text = "List[I32]" },
        { depth = 5, kind = ._TypeApplication, text = "List[I32]" },
        { depth = 6, kind = ._Name_Referenced, text = "List" },
        { depth = 6, kind = ._Argument, text = "I32" },
        { depth = 7, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Name_Referenced, text = "empty" },
    })

    expect_expression(t, "Map[\n    Str\n    , I32\n]", {
        { depth = 0, kind = ._File, text = "Map[\n    Str\n    , I32\n]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[\n    Str\n    , I32\n]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    })

    // but an argument ends with its line, so a line starting with an infix token doesn't continue it
    expect_expression(t, "Array[F32, count\n    * 2]", {
        { depth = 0, kind = ._File, text = "Array[F32, count\n    * 2]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[F32, count\n    * 2]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "F32" },
        { depth = 3, kind = ._Name_Referenced, text = "F32" },
        { depth = 2, kind = ._Argument, text = "count" },
        { depth = 3, kind = ._Name_Referenced, text = "count" },
        { depth = 2, kind = ._Error, text = "* 2" },
    }, { { message = "expected `,` or `]`, found `*`", at = "*" } })

    // inside a group, newlines mean nothing anywhere, so a `[` on the next line applies the type
    expect_expression(t, "(Slice\n    [I32])", {
        { depth = 0, kind = ._File, text = "(Slice\n    [I32])" },
        { depth = 1, kind = ._Group, text = "(Slice\n    [I32])" },
        { depth = 2, kind = ._TypeApplication, text = "Slice\n    [I32]" },
        { depth = 3, kind = ._Name_Referenced, text = "Slice" },
        { depth = 3, kind = ._Argument, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
    })
}
