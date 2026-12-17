package zen0__tests__lexer

import "core:testing"

@(test)
test_identifier_type :: proc(t: ^testing.T) {
    input: string

    input = "A"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "A" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "U8"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "U8" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "MyEnum"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "MyEnum" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "My_Enum_2"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "My_Enum_2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "Ab$"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "Ab" },
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "Abé"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "Ab" },
        { kind = ._Unknown, text = "é" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "A|- c"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "A" },
        { kind = ._Comment, text = "|- c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
