package zen0__tests__parser

import "core:testing"

import "../../src/shared"

@(test)
test_attach_docs_errors :: proc(t: ^testing.T) {
    expect_docs(t, "x :: a\n|> Nothing next", {}, { shared.Problem_DocOrphan {} })
    expect_docs(t, "|< Nothing previous\nx :: a", {}, { shared.Problem_DocOrphan {} })

    // code between a doc comment and an item stops it attaching
    expect_docs(t, "x :: {\n    _a,\n    |> Nothing next\n}", {}, { shared.Problem_DocOrphan {} })
    expect_docs(t, "x :: { |< Nothing previous\n    _a,\n}", {}, { shared.Problem_DocOrphan {} })

    // commas may only sit before a `|<`
    expect_docs(t, "x :: { _a |> Nothing next\n, _b }", {}, { shared.Problem_DocOrphan {} })

    // `|^` only comes before the first item
    expect_docs(t, "x :: a\n|^ Too late", {}, { shared.Problem_DocFileLate {} })

    // an orphan does not stop the next doc comment attaching
    expect_docs(t, "|< Nothing previous\n|> Next\nx :: a", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
    }, { shared.Problem_DocOrphan {} })
}
