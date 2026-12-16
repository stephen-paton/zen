package zen0__tests__lexer

import "core:testing"

@(test)
test_comment_edges :: proc(t: ^testing.T) {
    expect_tokens(t, "|-|",  {
        {._Comment, "|-|"},
        {._EOF, ""}
    })

    expect_tokens(t, "|--|", {
        {._Comment, "|--|"},
        {._EOF, ""}
    })

    expect_tokens(t, "|- a |- b -| c", {
        {._Comment, "|- a |- b -|"},
        {._Whitespace, " "},
        {._Unknown, "c"},
        {._EOF, ""}
    })
}
