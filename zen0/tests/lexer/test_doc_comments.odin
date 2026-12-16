package zen0__tests__lexer

import "core:testing"

@(test)
test_doc_comments :: proc(t: ^testing.T) {
    expect_tokens(t, "|> a -| b", {
        {._Comment_Doc_Next, "|> a -| b"},
        {._EOF, ""}
    })

    expect_tokens(t, "|> |---|---|", {
        {._Comment_Doc_Next, "|> |---|---|"},
        {._EOF, ""}
    })

    expect_tokens(t, "|< x", {
        {._Comment_Doc_Prev, "|< x"},
        {._EOF, ""}
    })

    expect_tokens(t, "|^ x", {
        {._Comment_Doc_File, "|^ x"},
        {._EOF, ""}
    })
}
