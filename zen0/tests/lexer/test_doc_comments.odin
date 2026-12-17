package zen0__tests__lexer

import "core:testing"

@(test)
test_doc_comments :: proc(t: ^testing.T) {
    input: string

    input = "|> a -| b"
    expect_tokens(t, input, {
        { kind = ._Comment_Doc_Next, text = "|> a -| b" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|> |---|---|"
    expect_tokens(t, input, {
        { kind = ._Comment_Doc_Next, text = "|> |---|---|" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|< x"
    expect_tokens(t, input, {
        { kind = ._Comment_Doc_Prev, text = "|< x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "|^ x"
    expect_tokens(t, input, {
        { kind = ._Comment_Doc_File, text = "|^ x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
