package zen0__tests__lexer

import "core:testing"

@(test)
test_unknown :: proc(t: ^testing.T) {
    input: string

    input = "|"
    expect_tokens(t, input, {
        {._Unknown, "|"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "é"
    expect_tokens(t, input, {
        {._Unknown, "é"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "\xff"
    expect_tokens(t, input, {
        {._Unknown, "\xff"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
