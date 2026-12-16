package zen0__tests__lexer

import "core:testing"

@(test)
test_unknown :: proc(t: ^testing.T) {
    expect_tokens(t, "|", {
        {._Unknown, "|"},
        {._EOF, ""}
    })
    
    expect_tokens(t, "é", {
        {._Unknown, "é"},
        {._EOF, ""}
    })

    expect_tokens(t, "\xff", {
        {._Unknown, "\xff"},
        {._EOF, ""}
    })
}
