package zen0__tests__lexer

import "core:testing"

@(test)
test_operators_comparison :: proc(t: ^testing.T) {
    input: string

    // every comparison operator
    input = "== != < <= > >="
    expect_tokens(t, input, {
        { kind = ._Equals_Equals, text = "==" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Bang_Equals, text = "!=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._LessThan, text = "<" },
        { kind = ._Whitespace, text = " " },
        { kind = ._LessThan_Equals, text = "<=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._Whitespace, text = " " },
        { kind = ._GreaterThan_Equals, text = ">=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the longest match wins, so `==` is one token
    input = "a==b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals_Equals, text = "==" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a=b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals, text = "=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a===b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals_Equals, text = "==" },
        { kind = ._Equals, text = "=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a!==b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Bang_Equals, text = "!=" },
        { kind = ._Equals, text = "=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a<=>b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._LessThan_Equals, text = "<=" },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // there's no `=<` or `=>`, so these are `=` then the comparison
    input = "a=<b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals, text = "=" },
        { kind = ._LessThan, text = "<" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a=>b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals, text = "=" },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // there's no `<<` or `>>` yet
    input = "a<<b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._LessThan, text = "<" },
        { kind = ._LessThan, text = "<" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a>>b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a comparison takes no `%` or `|` form
    input = "a<-b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._LessThan, text = "<" },
        { kind = ._Minus, text = "-" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a<%b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._LessThan, text = "<" },
        { kind = ._Percent, text = "%" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a+=b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Plus_Equals, text = "+=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a lone `!` is unknown
    input = "!"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "!" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "! ="
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "!" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Equals, text = "=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "!a"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "!" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a `|` form after a comparison starts its own token
    input = "a <|- note"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._LessThan, text = "<" },
        { kind = ._Comment, text = "|- note" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a >|> note"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._Comment_Doc_Next, text = "|> note" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
