package zen0__tests__lexer

import "core:testing"

@(test)
test_builtin_library :: proc(t: ^testing.T) {
    input: string

    input = "@"
    expect_tokens(t, input, {
        { kind = ._Builtin_Library, text = "@" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@.Bool"
    expect_tokens(t, input, {
        { kind = ._Builtin_Library, text = "@" },
        { kind = ._Unknown, text = "." },
        { kind = ._Identifier_Type, text = "Bool" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@ for"
    expect_tokens(t, input, {
        { kind = ._Builtin_Library, text = "@" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "for" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@@"
    expect_tokens(t, input, {
        { kind = ._Builtin_Library, text = "@" },
        { kind = ._Builtin_Library, text = "@" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
