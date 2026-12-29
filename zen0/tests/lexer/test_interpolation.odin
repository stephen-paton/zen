package zen0__tests__lexer

import "core:testing"

@(test)
test_interpolation :: proc(t: ^testing.T) {
    input: string

    input = "\"Hi @(name)!\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "Hi " },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "name" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Text, text = "!" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the parentheses of a call inside an interpolation are counted, so only the last `)` closes it
    input = "\"@(add(a, (b)))\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "add" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Comma, text = "," },
        { kind = ._Whitespace, text = " " },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // an empty interpolation (judged by the parser)
    input = "\"@()\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a string inside an interpolation is a string of its own, and interpolates again
    input = "\"a @(\"b @(f(c))\") d\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a " },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "b " },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Text, text = " d" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a line interpolates too, and its `"` stays text after an interpolation
    input = "|\"@(a) \"q\" @(b)"
    expect_tokens(t, input, {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Text, text = " \"q\" " },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a `@` that doesn't start `@(` is text
    input = "\"me@example.com @ x @\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "me@example.com @ x @" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // an escaped `@(` is text
    input = "\"\\@(x)\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "\\@(x)" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a raw string doesn't interpolate
    input = "@raw \"@(x)\""
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "@(x)" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@raw |\"@(x)"
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "@(x)" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // an interpolation holds code, so `@raw` and closed comments work inside it
    input = "\"@(@raw \"\\q\" |- c -|)\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "\\q" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Comment, text = "|- c -|" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // parentheses outside a string are plain, before and after it
    input = "f(\"@(a)\")"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Interpolation_Closer, text = ")" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `@` and `(` outside a string are not an interpolation
    input = "@(a)"
    expect_tokens(t, input, {
        { kind = ._BuiltinLibrary, text = "@" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
