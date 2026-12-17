package zen0__tests__lexer

import "core:testing"

@(test)
test_comment :: proc(t: ^testing.T) {
    input: string

    input = "|- hi"
    expect_tokens(t, input, {
        {._Comment, "|- hi"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|- hi -|x"
    expect_tokens(t, input, {
        {._Comment, "|- hi -|"},
        {._Unknown, "x"}, {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|- a\nb"
    expect_tokens(t, input, {
        {._Comment, "|- a"},
        {._Newline, "\n"},
        {._Unknown, "b"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|- a\r\n"
    expect_tokens(t, input, {
        {._Comment, "|- a"},
        {._Newline, "\r\n"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
