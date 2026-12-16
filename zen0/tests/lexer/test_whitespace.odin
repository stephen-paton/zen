package zen0__tests__lexer

import "core:testing"

@(test)
test_whitespace :: proc(t: ^testing.T) {
    expect_tokens(t, "   \t", {
        { kind = ._Whitespace, text = "   \t" },
        { kind = ._EOF, text = "" }
    })
}
