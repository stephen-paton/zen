package zen0__tests__lexer

import "core:testing"

@(test)
test_result_arrow :: proc(t: ^testing.T) {
    input: string

    input = "->"
    expect_tokens(t, input, {
        { kind = ._Minus_GreaterThan, text = "->" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "(x : I32) -> I32"
    expect_tokens(t, input, {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Colon, text = ":" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Type, text = "I32" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_GreaterThan, text = "->" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Type, text = "I32" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `->` takes nothing more, so a `=` after it is a token of its own
    input = "->="
    expect_tokens(t, input, {
        { kind = ._Minus_GreaterThan, text = "->" },
        { kind = ._Equals, text = "=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "-->"
    expect_tokens(t, input, {
        { kind = ._Minus, text = "-" },
        { kind = ._Minus_GreaterThan, text = "->" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // only a `-` directly followed by `>` is `->`
    input = "- >"
    expect_tokens(t, input, {
        { kind = ._Minus, text = "-" },
        { kind = ._Whitespace, text = " " },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "-%>"
    expect_tokens(t, input, {
        { kind = ._Minus_Percent, text = "-%" },
        { kind = ._GreaterThan, text = ">" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a `|` that starts a doc comment is still never part of an operator
    input = "a -|> b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus, text = "-" },
        { kind = ._Comment_Doc_Next, text = "|> b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
