package zen0__tests__lexer

import "core:testing"

@(test)
test_range_operators :: proc(t: ^testing.T) {
    input: string

    input = ".."
    expect_tokens(t, input, {
        { kind = ._Dot_Dot, text = ".." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "..<"
    expect_tokens(t, input, {
        { kind = ._Dot_Dot_LessThan, text = "..<" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "..="
    expect_tokens(t, input, {
        { kind = ._Dot_Dot_Equals, text = "..=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0..<n"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0" },
        { kind = ._Dot_Dot_LessThan, text = "..<" },
        { kind = ._Identifier_Value, text = "n" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1..=255"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Dot_Dot_Equals, text = "..=" },
        { kind = ._Number, text = "255" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a.."
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Dot_Dot, text = ".." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a number's `.` joins only before a letter or digit, so a range after a number keeps both its dots
    input = "0.5..<1.5"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0.5" },
        { kind = ._Dot_Dot_LessThan, text = "..<" },
        { kind = ._Number, text = "1.5" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the longest operator that matches is taken
    input = "..."
    expect_tokens(t, input, {
        { kind = ._Dot_Dot, text = ".." },
        { kind = ._Dot, text = "." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "..<="
    expect_tokens(t, input, {
        { kind = ._Dot_Dot_LessThan, text = "..<" },
        { kind = ._Equals, text = "=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // dots apart are two `.`
    input = ". ."
    expect_tokens(t, input, {
        { kind = ._Dot, text = "." },
        { kind = ._Whitespace, text = " " },
        { kind = ._Dot, text = "." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = ".. <"
    expect_tokens(t, input, {
        { kind = ._Dot_Dot, text = ".." },
        { kind = ._Whitespace, text = " " },
        { kind = ._LessThan, text = "<" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
