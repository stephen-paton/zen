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

    expect_significant(t, "a\n\nb", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._EOF, text = "" }
    })
}
