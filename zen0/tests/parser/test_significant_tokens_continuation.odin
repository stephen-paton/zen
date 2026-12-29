package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens_continuation :: proc(t: ^testing.T) {
    // a line that starts with an infix token continues the line before it
    expect_significant(t, "a\n+ b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Plus, text = "+" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\r\n    - b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Minus, text = "-" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n.b\n.c\nd", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "d" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n== b\n@and c\n@or d", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals_Equals, text = "==" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Keyword_And, text = "@and" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Keyword_Or, text = "@or" },
        { kind = ._Identifier_Value, text = "d" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n= b\n+= c\n: d\n, e", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Equals, text = "=" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Plus_Equals, text = "+=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Colon, text = ":" },
        { kind = ._Identifier_Value, text = "d" },
        { kind = ._Comma, text = "," },
        { kind = ._Identifier_Value, text = "e" },
        { kind = ._EOF, text = "" }
    })

    // the range operators included (`..` takes no end, so the line after it starts a line of its own)
    expect_significant(t, "a\n..<b\n..=c\n..\nd", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Dot_Dot_LessThan, text = "..<" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Dot_Dot_Equals, text = "..=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Dot_Dot, text = ".." },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "d" },
        { kind = ._EOF, text = "" },
    })

    // across comment lines too
    expect_significant(t, "a\n|- note\n+ b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Plus, text = "+" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // but not across a blank line
    expect_significant(t, "a\n\n+ b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // a prefix-only operator, a closer or a keyword that begins something starts a line of its own
    expect_significant(t, "a\n!b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Bang, text = "!" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "@block { a\n}", {
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n@do", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n@block", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._EOF, text = "" }
    })

    // `|:` is no longer a token, so it is a `|` then a `:`
    expect_significant(t, "a\n|: b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Unknown, text = "|" },
        { kind = ._Colon, text = ":" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
}
