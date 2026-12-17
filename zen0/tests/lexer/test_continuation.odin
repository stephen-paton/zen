package zen0__tests__lexer

import "core:testing"

@(test)
test_continuation :: proc(t: ^testing.T) {
    expect_tokens(t, "|:", {
        {._Continuation, "|:"},
        {._EOF, ""}
    })

    expect_tokens(t, "|::", {
        {._Continuation, "|:"},
        {._Unknown, ":"},
        {._EOF, ""}
    })

    expect_tokens(t, "|:-c", {
        {._Continuation, "|:"},
        {._Unknown, "-"},
        {._Unknown, "c"},
        {._EOF, ""}
    })

    expect_tokens(t, "a\n|: b", {
        {._Unknown, "a"},
        {._Newline, "\n"},
        {._Continuation, "|:"},
        {._Whitespace, " "},
        {._Unknown, "b"},
        {._EOF, ""}
    })

    expect_tokens(t, "|: |- note", {
        {._Continuation, "|:"},
        {._Whitespace, " "},
        {._Comment, "|- note"},
        {._EOF, ""}
    })
}
