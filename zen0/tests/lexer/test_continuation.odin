package zen0__tests__lexer

import "core:testing"

@(test)
test_continuation :: proc(t: ^testing.T) {
    input: string

    input = "|:"
    expect_tokens(t, input, {
        { kind = ._Continuation, text = "|:" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|::"
    expect_tokens(t, input, {
        { kind = ._Continuation, text = "|:" },
        { kind = ._Unknown, text = ":" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|:-c"
    expect_tokens(t, input, {
        { kind = ._Continuation, text = "|:" },
        { kind = ._Unknown, text = "-" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a\n|: b"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|: |- note"
    expect_tokens(t, input, {
        { kind = ._Continuation, text = "|:" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Comment, text = "|- note" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
