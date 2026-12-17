package zen0__tests__lexer

import "core:testing"

@(test)
test_identifier_type :: proc(t: ^testing.T) {
    input: string

    input = "A"
    expect_tokens(t, input, {
        {._Identifier_Type, "A"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "U8"
    expect_tokens(t, input, {
        {._Identifier_Type, "U8"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "MyEnum"
    expect_tokens(t, input, {
        {._Identifier_Type, "MyEnum"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "My_Enum_2"
    expect_tokens(t, input, {
        {._Identifier_Type, "My_Enum_2"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "Ab$"
    expect_tokens(t, input, {
        {._Identifier_Type, "Ab"},
        {._Unknown, "$"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "Abé"
    expect_tokens(t, input, {
        {._Identifier_Type, "Ab"},
        {._Unknown, "é"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "A|- c"
    expect_tokens(t, input, {
        {._Identifier_Type, "A"},
        {._Comment, "|- c"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "a"
    expect_tokens(t, input, {
        {._Unknown, "a"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
