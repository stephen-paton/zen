package zen0__tests__lexer

import "core:testing"

@(test)
test_string :: proc(t: ^testing.T) {
    input: string

    input = "\"abc\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "abc" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // empty text is no token
    input = "\"\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // spaces and comment markers inside a string are its text
    input = "\"a b |- c\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a b |- c" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "\"é\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "é" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // every escape
    input = "\"\\n\\t\\r\\\\\\\"\\@\\u{41}\\u{1F600}\\u{1f600}\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "\\n\\t\\r\\\\\\\"\\@\\u{41}\\u{1F600}\\u{1f600}" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the edges of the scalar values
    input = "\"\\u{0}\\u{D7FF}\\u{E000}\\u{10FFFF}\\u{000041}\""
    expect_tokens(t, input, {
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "\\u{0}\\u{D7FF}\\u{E000}\\u{10FFFF}\\u{000041}" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a closed string ends its token, so code follows
    input = "x :: \"a\".b \"c\""
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Colon, text = ":" },
        { kind = ._Colon, text = ":" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a raw string has no escapes, so its first `"` closes it
    input = "@raw \"C:\\dir\\q\""
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "C:\\dir\\q" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@raw \"a\\\""
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a\\" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@raw \t \"x\""
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " \t " },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "x" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a line runs to the end of the line, with `"` as text (even straight after `|"`)
    input = "|\"\"hi\" |- to \"|"
    expect_tokens(t, input, {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "\"hi\" |- to \"|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a bare line is empty
    input = "|\""
    expect_tokens(t, input, {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|\"\\\"\\u{41}"
    expect_tokens(t, input, {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "\\\"\\u{41}" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // each line is its own opener, after any indentation or closed comments
    input = "|\"a\n  |- c -||\"b\r\n|\"c"
    expect_tokens(t, input, {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Whitespace, text = "  " },
        { kind = ._Comment, text = "|- c -|" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "b" },
        { kind = ._Newline, text = "\r\n" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `@raw` is per line
    input = "@raw |\"\\q\n@raw |\"\\z"
    expect_tokens(t, input, {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "\\q" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._Whitespace, text = " " },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "\\z" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
