package zen0__tests__lexer

import "core:testing"

@(test)
test_unknown :: proc(t: ^testing.T) {
    input: string

    input = "|"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "é"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "é" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "\xff"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "\xff" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
