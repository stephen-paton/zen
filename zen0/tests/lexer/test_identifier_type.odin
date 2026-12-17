package zen0__tests__lexer

import "core:testing"

@(test)
test_identifier_type :: proc(t: ^testing.T) {
    expect_tokens(t, "A", {
        {._Identifier_Type, "A"},
        {._EOF, ""}
    })

    expect_tokens(t, "U8", {
        {._Identifier_Type, "U8"},
        {._EOF, ""}
    })

    expect_tokens(t, "MyEnum", {
        {._Identifier_Type, "MyEnum"},
        {._EOF, ""}
    })

    expect_tokens(t, "My_Enum_2", {
        {._Identifier_Type, "My_Enum_2"},
        {._EOF, ""}
    })

    expect_tokens(t, "Ab$", {
        {._Identifier_Type, "Ab"},
        {._Unknown, "$"},
        {._EOF, ""}
    })

    expect_tokens(t, "Abé", {
        {._Identifier_Type, "Ab"},
        {._Unknown, "é"},
        {._EOF, ""}
    })

    expect_tokens(t, "A|- c", {
        {._Identifier_Type, "A"},
        {._Comment, "|- c"},
        {._EOF, ""}
    })

    expect_tokens(t, "a", {
        {._Unknown, "a"},
        {._EOF, ""}
    })
}
