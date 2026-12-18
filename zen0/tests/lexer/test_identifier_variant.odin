package zen0__tests__lexer

import "core:testing"

@(test)
test_identifier_variant :: proc(t: ^testing.T) {
    input: string

    input = "_a"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "_a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_1"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "_1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_snake_case"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "_snake_case" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_A"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "_A" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "__x"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "__x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "__"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "__" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_ab$"
    expect_tokens(t, input, {
        { kind = ._Identifier_Variant, text = "_ab" },
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a_"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a_" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "MyEnum _a"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "MyEnum" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Variant, text = "_a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
