package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens :: proc(t: ^testing.T) {
    expect_significant(t, "", {
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a |- c\nb", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "|> doc\na", {
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })

    // a run of newlines is seen as its first newline
    expect_significant(t, "a\n\nb", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // with any trivia between them
    expect_significant(t, "a\n  |- c\n\nb", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._EOF, text = "" }
    })

    // inside `[ ]`, newlines are always seen, with no continuation (only the parser knows whether they end a list item)
    expect_significant(t, "T[a\n* b]", {
        { kind = ._Identifier_Type, text = "T" },
        { kind = ._Delimiter_Opener_Bracket, text = "[" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Bracket, text = "]" },
        { kind = ._EOF, text = "" }
    })

    // and after the `]`, a line starting with an infix token continues the one before it again
    expect_significant(t, "T[a]\n* b", {
        { kind = ._Identifier_Type, text = "T" },
        { kind = ._Delimiter_Opener_Bracket, text = "[" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Delimiter_Closer_Bracket, text = "]" },
        { kind = ._Star, text = "*" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
}
