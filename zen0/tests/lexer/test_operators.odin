package zen0__tests__lexer

import "core:testing"

@(test)
test_operators :: proc(t: ^testing.T) {
    input: string

    // every form of each operator, families in precedence order (loosest first)
    input = "+ +% +| += +%= +|="
    expect_tokens(t, input, {
        { kind = ._Plus, text = "+" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Plus_Percent, text = "+%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Plus_Pipe, text = "+|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Plus_Equals, text = "+=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Plus_Percent_Equals, text = "+%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Plus_Pipe_Equals, text = "+|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "- -% -| -= -%= -|="
    expect_tokens(t, input, {
        { kind = ._Minus, text = "-" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_Percent, text = "-%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_Pipe, text = "-|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_Equals, text = "-=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_Percent_Equals, text = "-%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus_Pipe_Equals, text = "-|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "* *% *| *= *%= *|="
    expect_tokens(t, input, {
        { kind = ._Star, text = "*" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Percent, text = "*%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Pipe, text = "*|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Equals, text = "*=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Percent_Equals, text = "*%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Pipe_Equals, text = "*|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "** **% **| **= **%= **|="
    expect_tokens(t, input, {
        { kind = ._Star_Star, text = "**" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Star_Percent, text = "**%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Star_Pipe, text = "**|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Star_Equals, text = "**=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Star_Percent_Equals, text = "**%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Star_Star_Pipe_Equals, text = "**|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "/ /% /| /= /%= /|="
    expect_tokens(t, input, {
        { kind = ._Slash, text = "/" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Percent, text = "/%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Pipe, text = "/|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Equals, text = "/=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Percent_Equals, text = "/%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Pipe_Equals, text = "/|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "// //% //| //= //%= //|="
    expect_tokens(t, input, {
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Slash_Percent, text = "//%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Slash_Pipe, text = "//|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Slash_Equals, text = "//=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Slash_Percent_Equals, text = "//%=" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Slash_Slash_Pipe_Equals, text = "//|=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "% %="
    expect_tokens(t, input, {
        { kind = ._Percent, text = "%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Percent_Equals, text = "%=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "%% %%="
    expect_tokens(t, input, {
        { kind = ._Percent_Percent, text = "%%" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Percent_Percent_Equals, text = "%%=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the longest match wins, so `**` is one token
    input = "a**b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // there's no `*-`, so this is `*` then `-`
    input = "a*-b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Star, text = "*" },
        { kind = ._Minus, text = "-" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // there's no `--`, so this is `-` twice
    input = "a--b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Minus, text = "-" },
        { kind = ._Minus, text = "-" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a-%-b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Minus_Percent, text = "-%" },
        { kind = ._Minus, text = "-" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a --|y"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Minus, text = "-" },
        { kind = ._Minus_Pipe, text = "-|" },
        { kind = ._Identifier_Value, text = "y" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a//b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a**=b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Star_Star_Equals, text = "**=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a third character starts a new operator
    input = "***"
    expect_tokens(t, input, {
        { kind = ._Star_Star, text = "**" },
        { kind = ._Star, text = "*" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "///"
    expect_tokens(t, input, {
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Slash, text = "/" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "%%%"
    expect_tokens(t, input, {
        { kind = ._Percent_Percent, text = "%%" },
        { kind = ._Percent, text = "%" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `%` and `%%` have no wrapping or saturating forms
    input = "%%="
    expect_tokens(t, input, {
        { kind = ._Percent_Percent_Equals, text = "%%=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "%|"
    expect_tokens(t, input, {
        { kind = ._Percent, text = "%" },
        { kind = ._Unknown, text = "|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "%%%="
    expect_tokens(t, input, {
        { kind = ._Percent_Percent, text = "%%" },
        { kind = ._Percent_Equals, text = "%=" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a form is one `%` or one `|`, never both
    input = "-%|"
    expect_tokens(t, input, {
        { kind = ._Minus_Percent, text = "-%" },
        { kind = ._Unknown, text = "|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
