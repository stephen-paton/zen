package zen0__tests__lexer

import "core:testing"

@(test)
test_newlines :: proc(t: ^testing.T) {
    input: string

    input = "\n"
    expect_tokens(t, input, {
        { kind = ._Newline, text = "\n" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "\r\n"
    expect_tokens(t, input, {
        { kind = ._Newline, text = "\r\n" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "\r"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "\r" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
