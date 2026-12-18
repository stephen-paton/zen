package zen0__tests__lexer

import "core:testing"

@(test)
test_dot :: proc(t: ^testing.T) {
    input: string

    input = "."
    expect_tokens(t, input, {
        { kind = ._Dot, text = "." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a.b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "A.b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "A" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a . b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Dot, text = "." },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = ".|- c"
    expect_tokens(t, input, {
        { kind = ._Dot, text = "." },
        { kind = ._Comment, text = "|- c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
