package zen0__tests__lexer

import "core:testing"

@(test)
test_comment_edges :: proc(t: ^testing.T) {
    input: string
    
    input = "|-|"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|-|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|--|"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|--|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|- a |- b -| c"
    expect_tokens(t, input, {
        { kind = ._Comment, text = "|- a |- b -|" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
