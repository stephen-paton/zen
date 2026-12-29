package zen0__tests__parser

import "core:testing"

@(test)
test_parse_unsettled_brackets :: proc(t: ^testing.T) {
    // a `[` after something that may be a type or a value is an unsettled step (applying a type or indexing a value)
    expect_expression(t, "@block {\n    @give Pair\n}[I32, Str]", {
        { depth = 0, kind = ._File, text = "@block {\n    @give Pair\n}[I32, Str]" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "@block {\n    @give Pair\n}[I32, Str]" },
        { depth = 2, kind = ._Block, text = "@block {\n    @give Pair\n}" },
        { depth = 3, kind = ._Give, text = "@give Pair" },
        { depth = 4, kind = ._Name_Referenced, text = "Pair" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[I32, Str]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "Str" },
        { depth = 4, kind = ._Name_Referenced, text = "Str" },
    })

    // a call may give a type, so a `[` after one is unsettled too
    expect_expression(t, "make(n)[I32]", {
        { depth = 0, kind = ._File, text = "make(n)[I32]" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "make(n)[I32]" },
        { depth = 2, kind = ._Call, text = "make(n)" },
        { depth = 3, kind = ._Name_Referenced, text = "make" },
        { depth = 3, kind = ._Argument, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[I32]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
    })

    // every postfix step after it joins the unsettled node
    expect_expression(t, "make(n)[I32](x).y[z]", {
        { depth = 0, kind = ._File, text = "make(n)[I32](x).y[z]" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "make(n)[I32](x).y[z]" },
        { depth = 2, kind = ._Call, text = "make(n)" },
        { depth = 3, kind = ._Name_Referenced, text = "make" },
        { depth = 3, kind = ._Argument, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[I32]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Unsettled_Parens, text = "(x)" },
        { depth = 3, kind = ._Unsettled_ParenListItem, text = "x" },
        { depth = 4, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Name_Referenced, text = "y" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[z]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "z" },
        { depth = 4, kind = ._Name_Referenced, text = "z" },
    })

    // a named list item and a whole `_` list item stay unsettled
    expect_expression(t, "make(n)[_, a = 1]", {
        { depth = 0, kind = ._File, text = "make(n)[_, a = 1]" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "make(n)[_, a = 1]" },
        { depth = 2, kind = ._Call, text = "make(n)" },
        { depth = 3, kind = ._Name_Referenced, text = "make" },
        { depth = 3, kind = ._Argument, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[_, a = 1]" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "_" },
        { depth = 4, kind = ._Unsettled_Blank, text = "_" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "a = 1" },
        { depth = 4, kind = ._Name_Referenced, text = "a" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    // a missing `]`
    expect_expression(t, "make(n)[I32", {
        { depth = 0, kind = ._File, text = "make(n)[I32" },
        { depth = 1, kind = ._Unsettled_Postfix, text = "make(n)[I32" },
        { depth = 2, kind = ._Call, text = "make(n)" },
        { depth = 3, kind = ._Name_Referenced, text = "make" },
        { depth = 3, kind = ._Argument, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Unsettled_Brackets, text = "[I32" },
        { depth = 3, kind = ._Unsettled_BracketListItem, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
    }, { { message = "expected `]`, found the end of the file", at = "" } })
}
