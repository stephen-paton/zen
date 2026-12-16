package zen0__tests__lexer

import "core:testing"

@(test)
test_comment :: proc(t: ^testing.T) {
    expect_tokens(t, "|- hi", {
        {._Comment, "|- hi"},
        {._EOF, ""}
    })

    expect_tokens(t, "|- hi -|x", {
        {._Comment, "|- hi -|"},
        {._Unknown, "x"}, {._EOF, ""}
    })

    expect_tokens(t, "|- a\nb", {
        {._Comment, "|- a"},
        {._Newline, "\n"},
        {._Unknown, "b"},
        {._EOF, ""}
    })

    expect_tokens(t, "|- a\r\n", {
        {._Comment, "|- a"},
        {._Newline, "\r\n"},
        {._EOF, ""}
    })
}
