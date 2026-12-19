package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens_continuation :: proc(t: ^testing.T) {
    expect_significant(t, "a\n|: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\r\n    |: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n\n|: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n|- note\n|: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n|: b\n|: c\nd", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "d" },
        { kind = ._EOF, text = "" }
    })

    // not after a newline, so left in for the parser to report
    expect_significant(t, "a |: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "|: a", {
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
}
