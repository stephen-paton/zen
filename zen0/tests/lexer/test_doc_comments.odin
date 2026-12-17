package zen0__tests__lexer

import "core:testing"

@(test)
test_doc_comments :: proc(t: ^testing.T) {
    input: string

    input = "|> a -| b"
    expect_tokens(t, input, {
        {._Comment_Doc_Next, "|> a -| b"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|> |---|---|"
    expect_tokens(t, input, {
        {._Comment_Doc_Next, "|> |---|---|"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|< x"
    expect_tokens(t, input, {
        {._Comment_Doc_Prev, "|< x"},
        {._EOF, ""}
    })
    expect_lossless(t, input)

    input = "|^ x"
    expect_tokens(t, input, {
        {._Comment_Doc_File, "|^ x"},
        {._EOF, ""}
    })
    expect_lossless(t, input)
}
