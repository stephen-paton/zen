package zen0__tests__parser

import "core:testing"

@(test)
test_attach_docs_errors :: proc(t: ^testing.T) {
    expect_docs(t, "x :: a\n|> Nothing next", {}, { "doc comment has nothing to document" })

    expect_docs(t, "|< Nothing previous\nx :: a", {}, { "doc comment has nothing to document" })

    // code between a doc comment and an item stops it attaching
    expect_docs(t, "x :: {\n    _a,\n    |> Nothing next\n}", {}, { "doc comment has nothing to document" })

    expect_docs(t, "x :: { |< Nothing previous\n    _a,\n}", {}, { "doc comment has nothing to document" })

    // commas may only sit before a `|<`
    expect_docs(t, "x :: { _a |> Nothing next\n, _b }", {}, { "doc comment has nothing to document" })

    // `|^` only comes before the first item
    expect_docs(t, "x :: a\n|^ Too late", {}, { "a file doc comment must come before the first item" })

    // an orphan does not stop the next doc comment attaching
    expect_docs(t, "|< Nothing previous\n|> Next\nx :: a", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
    }, { "doc comment has nothing to document" })
}
