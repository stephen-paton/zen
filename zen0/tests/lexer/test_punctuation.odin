package zen0__tests__lexer

import "core:testing"

@(test)
test_punctuation :: proc(t: ^testing.T) {
    input: string

    input = ":=,(){}[]"
    expect_tokens(t, input, {
        { kind = ._Colon, text = ":" },
        { kind = ._Equals, text = "=" },
        { kind = ._Comma, text = "," },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Delimiter_Opener_Bracket, text = "[" },
        { kind = ._Delimiter_Closer_Bracket, text = "]" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `::` is two colons, so spacing never matters
    input = "x::y"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._Colon, text = ":" },
        { kind = ._Colon, text = ":" },
        { kind = ._Identifier_Value, text = "y" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "x : : y"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Colon, text = ":" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Colon, text = ":" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "y" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "_ = a"
    expect_tokens(t, input, {
        { kind = ._Underscore, text = "_" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Equals, text = "=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "T[_]"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "T" },
        { kind = ._Delimiter_Opener_Bracket, text = "[" },
        { kind = ._Underscore, text = "_" },
        { kind = ._Delimiter_Closer_Bracket, text = "]" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the milestone form (every token is now lexed)
    input = "Name :: @.Enum { _a, _b }"
    expect_tokens(t, input, {
        { kind = ._Identifier_Type, text = "Name" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Colon, text = ":" },
        { kind = ._Colon, text = ":" },
        { kind = ._Whitespace, text = " " },
        { kind = ._BuiltinLibrary, text = "@" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Type, text = "Enum" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Variant, text = "_a" },
        { kind = ._Comma, text = "," },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Variant, text = "_b" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
