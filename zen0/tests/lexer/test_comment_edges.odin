package zen0__tests__lexer

import "core:testing"

@(test)
test_comment_edges :: proc(t: ^testing.T) {
    input: string
    
    input = "|-|"
    expect_tokens(t, input,  {
        {._Comment, "|-|"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|--|"
    expect_tokens(t, input, {
        {._Comment, "|--|"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|- a |- b -| c"
    expect_tokens(t, input, {
        {._Comment, "|- a |- b -|"},
        {._Whitespace, " "},
        {._Unknown, "c"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
