package zen0__tests__lexer

import "core:testing"

@(test)
test_identifier_value :: proc(t: ^testing.T) {
    input: string

    input = "a"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "count"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "count" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "max_Size_2"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "max_Size_2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "ab$"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "ab" },
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "abé"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "ab" },
        { kind = ._Unknown, text = "é" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a B"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Type, text = "B" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
