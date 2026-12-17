package zen0__tests__lexer

import "core:testing"

@(test)
test_empty :: proc(t: ^testing.T) {
    input: string

    input = ""
    expect_tokens(t, input, {
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
