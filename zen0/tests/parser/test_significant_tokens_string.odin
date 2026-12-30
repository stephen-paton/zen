package zen0__tests__parser

import "core:testing"

@(test)
test_significant_tokens_string :: proc(t: ^testing.T) {
    // a misplaced `@raw` is trivia (the lexer has reported it)
    expect_significant(t, "x :: @raw 5", {
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._Colon, text = ":" },
        { kind = ._Colon, text = ":" },
        { kind = ._Number, text = "5" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "@raw @raw \"a\"", {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "@raw\n\"a\"", {
        { kind = ._Newline, text = "\n" },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })

    // inside a run of newlines too (so the line after it can continue the one before it)
    expect_significant(t, "a\n@raw\n+ b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Plus, text = "+" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // a placed `@raw` is significant
    expect_significant(t, "@raw |\"a", {
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._EOF, text = "" }
    })

    // the newlines before a `|"` line are trivia, with any comment lines among them
    expect_significant(t, "a\n|\"b\n  |- c\n  |\"d", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "b" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "d" },
        { kind = ._EOF, text = "" }
    })

    // but not across a blank line
    expect_significant(t, "a\n|\"b\n\n  |\"d", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "b" },
        { kind = ._Newline, text = "\n" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "d" },
        { kind = ._EOF, text = "" }
    })

    expect_significant(t, "a\n@raw |\"b", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Keyword_Raw, text = "@raw" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "b" },
        { kind = ._EOF, text = "" }
    })

    // an inline string doesn't continue the line before it
    expect_significant(t, "a\n\"b\"", {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._String_Opener, text = "\"" },
        { kind = ._String_Text, text = "b" },
        { kind = ._String_Closer, text = "\"" },
        { kind = ._EOF, text = "" }
    })

    // the newline after the last `|"` line stays
    expect_significant(t, "|\"a\nb", {
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
}
