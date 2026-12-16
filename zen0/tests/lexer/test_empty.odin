package zen0__tests__lexer

import "core:testing"

@(test)
test_empty :: proc(t: ^testing.T) {
    expect_tokens(t, "", {
        { kind = ._EOF, text = "" }
    })
}
