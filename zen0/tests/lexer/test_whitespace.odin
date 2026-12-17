package zen0__tests__lexer

import "core:testing"

@(test)
test_whitespace :: proc(t: ^testing.T) {
    input: string

    input = "   \t"
    expect_tokens(t, input, {
        { kind = ._Whitespace, text = "   \t" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
