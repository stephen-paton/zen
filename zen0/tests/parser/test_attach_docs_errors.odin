package zen0__tests__parser

import "core:testing"

@(test)
test_attach_docs_errors :: proc(t: ^testing.T) {
    expect_docs(t, "x :: a\n|> Nothing next", {}, { { message = "doc comment has nothing to document", at = "|> Nothing next" } })
    expect_docs(t, "|< Nothing previous\nx :: a", {}, { { message = "doc comment has nothing to document", at = "|< Nothing previous" } })

    // code between a doc comment and an item stops it attaching
    expect_docs(t, "x :: {\n    _a,\n    |> Nothing next\n}", {}, { { message = "doc comment has nothing to document", at = "|> Nothing next" } })
    expect_docs(t, "x :: { |< Nothing previous\n    _a,\n}", {}, { { message = "doc comment has nothing to document", at = "|< Nothing previous" } })

    // commas may only sit before a `|<`
    expect_docs(t, "x :: { _a |> Nothing next\n, _b }", {}, { { message = "doc comment has nothing to document", at = "|> Nothing next" } })

    // `|^` only comes before the first item
    expect_docs(t, "x :: a\n|^ Too late", {}, { { message = "a file doc comment must come before the first declaration", at = "|^ Too late" } })

    // an orphan does not stop the next doc comment attaching
    expect_docs(t, "|< Nothing previous\n|> Next\nx :: a", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
    }, { { message = "doc comment has nothing to document", at = "|< Nothing previous" } })

    // an item left unclosed ends at its last real token (newlines after it belong to its parent), so a `|<` on a line
    // after it still documents it
    expect_docs(t, "x :: (\n|< After\n", {
        { comment = "|< After", kind = ._Declaration, text = "x :: (" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" } })

    expect_docs(t, "x :: (p +\n|< After\n]", {
        { comment = "|< After", kind = ._Declaration, text = "x :: (p +" },
    }, { { message = "`(` has no closing `)`", at = "(" }, { message = "expected an expression, found a newline", at = "\n" }, { message = "`]` has no opening `[`", at = "]" } })
}
