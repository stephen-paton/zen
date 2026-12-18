package zen0__tests__lexer

import "core:testing"

@(test)
test_underscore :: proc(t: ^testing.T) {
    input: string

    input = "_"
    expect_tokens(t, input, {
        { kind = ._Underscore, text = "_" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_ a"
    expect_tokens(t, input, {
        { kind = ._Underscore, text = "_" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_$"
    expect_tokens(t, input, {
        { kind = ._Underscore, text = "_" },
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_.a"
    expect_tokens(t, input, {
        { kind = ._Underscore, text = "_" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
