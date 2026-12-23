package zen0__tests__lexer

import "core:testing"

@(test)
test_keyword :: proc(t: ^testing.T) {
    input: string

    input = "@for"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@for" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@zip"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@zip" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@for_Each2"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@for_Each2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@For"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@For" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@_x"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@_x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@1"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@for$"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@for" },
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a@zip b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Keyword, text = "@zip" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
