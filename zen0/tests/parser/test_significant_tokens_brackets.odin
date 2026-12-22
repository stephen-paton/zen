package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens_brackets :: proc(t: ^testing.T) {
    // inside `( )`, newlines are trivia
    expect_significant(t, "(a\nb)", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // and inside a brace literal
    expect_significant(t, "{ a\n\nb }", {
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // but not inside a block, where newlines end lines
    expect_significant(t, "@do {\na\n}", {
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // the nearest bracket decides
    expect_significant(t, "(@do {\na\n})", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "@do { (a\nb) }", {
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._EOF, text = "" }
    })

    // a `{` is a block only directly after `@do`
    expect_significant(t, "(@do\n{\na\n})", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // after the closer, newlines end lines again
    expect_significant(t, "(a)\nb", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // a continuation is trivia there too
    expect_significant(t, "(a\n|: b)", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // but one that doesn't follow a newline is still seen
    expect_significant(t, "(a |: b)", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // a closer ends anything left open inside it
    expect_significant(t, "@do { f(a\n}\nb", {
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // and a closer with nothing to close changes nothing
    expect_significant(t, "(a\n}\nb)", {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._EOF, text = "" }
    })

    // an interpolation ends with its line, along with anything left open inside it
    expect_significant(t, "@do { |\" @(f(a\nb\n}", {
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Brace_Open, text = "{" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = " " },
        { kind = ._Interpolation_Open, text = "@(" },
        { kind = ._Identifier_Value, text = "f" },
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Brace_Close, text = "}" },
        { kind = ._EOF, text = "" }
    })
}
