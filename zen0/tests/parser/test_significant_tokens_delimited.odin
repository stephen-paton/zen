package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens_delimited :: proc(t: ^testing.T) {
    // inside `( )`, newlines are always seen, with no continuation (only the parser knows whether they mean nothing
    // there, inside a group, or end a list item, inside a list)
    expect_significant(t, "(a\nb)", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "(a\n+ b)", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "f(a\n\n, b)", {
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Comma, text = "," },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // and inside a brace literal
    expect_significant(t, "{ a\n\nb }", {
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // but not inside a block, where newlines end lines
    expect_significant(t, "@block {\na\n}", {
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // the nearest delimited region decides
    expect_significant(t, "(@block {\na\n})", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // a body is a block too
    expect_significant(t, "(@loop @do {\na\n})", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Keyword_Loop, text = "@loop" },
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "@block { (a\nb) }", {
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // a `{` is a block only directly after `@block` or `@do`
    expect_significant(t, "(@block\n{\na\n})", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // after the closer, newlines end lines again
    expect_significant(t, "(a)\nb", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // a closer ends anything left open inside it
    expect_significant(t, "@block { f(a\n}\nb", {
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // and a closer with nothing to close changes nothing
    expect_significant(t, "(a\n}\nb)", {
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Delimiter_Closer_Paren, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // an interpolation ends with its line, along with anything left open inside it
    expect_significant(t, "@block { |\" @(f(a\nb\n}", {
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = " " },
        { kind = ._Interpolation_Opener, text = "@(" },
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Delimiter_Opener_Paren, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Delimiter_Closer_Brace, text = "}" },
        { kind = ._EOF, text = "" }
    })
}
