package zen0__tests__lexer

import "core:testing"

@(test)
test_comment :: proc(t: ^testing.T) {
    input: string

    input = "|- hi"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|- hi" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|- hi -|x"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|- hi -|" },
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|- a\nb"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|- a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|- a\r\n"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|- a" },
        { kind = ._Newline, text = "\r\n" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
