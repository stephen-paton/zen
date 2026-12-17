package zen0__tests__lexer

import "core:testing"

@(test)
test_continuation :: proc(t: ^testing.T) {
    input: string

    input = "|:"
    expect_tokens(t, input, {
        {._Continuation, "|:"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|::"
    expect_tokens(t, input, {
        {._Continuation, "|:"},
        {._Unknown, ":"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|:-c"
    expect_tokens(t, input, {
        {._Continuation, "|:"},
        {._Unknown, "-"},
        {._Unknown, "c"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "a\n|: b"
    expect_tokens(t, input, {
        {._Unknown, "a"},
        {._Newline, "\n"},
        {._Continuation, "|:"},
        {._Whitespace, " "},
        {._Unknown, "b"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|: |- note"
    expect_tokens(t, input, {
        {._Continuation, "|:"},
        {._Whitespace, " "},
        {._Comment, "|- note"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
