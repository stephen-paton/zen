package zen0__tests__lexer

import "core:testing"

test_newlines :: proc(t: ^testing.T) {
    expect_tokens(t, "\n", {
        { kind = ._Newline, text = "\n" },
        { kind = ._EOF, text = "" }
    })

    expect_tokens(t, "\r\n", {
        { kind = ._Newline, text = "\r\n" },
        { kind = ._EOF, text = "" }
    })

    expect_tokens(t, "\r", {
        { kind = ._Unknown, text = "\r" }
    })
}
