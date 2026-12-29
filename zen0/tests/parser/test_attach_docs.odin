package zen0__tests__parser

import "core:testing"

@(test)
test_attach_docs :: proc(t: ^testing.T) {
    expect_docs(t, "|> Next\nx :: a", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
    })

    expect_docs(t, "x :: a |< Previous", {
        { comment = "|< Previous", kind = ._Declaration, text = "x :: a" },
    })

    // blank lines do not break attachment, either way
    expect_docs(t, "|> Next\n\n\nx :: a\n\n\n|< Previous", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
        { comment = "|< Previous", kind = ._Declaration, text = "x :: a" },
    })

    // several lines document the same item, in order
    expect_docs(t, "|> One\n|> Two\nx :: a", {
        { comment = "|> One", kind = ._Declaration, text = "x :: a" },
        { comment = "|> Two", kind = ._Declaration, text = "x :: a" },
    })

    // plain comments may sit between a doc comment and its item
    expect_docs(t, "|> Next\n|- Not a doc comment\nx :: a", {
        { comment = "|> Next", kind = ._Declaration, text = "x :: a" },
    })

    expect_docs(t, "|^ File\n\nx :: a", {
        { comment = "|^ File", kind = ._File, text = "|^ File\n\nx :: a" },
    })

    // brace list items, with commas allowed before a `|<`
    expect_docs(t, "Color :: @.Enum {\n    |> Red\n    _red, |< Also red\n    _green |< Green\n    ,\n}", {
        { comment = "|> Red", kind = ._Unsettled_BraceListItem, text = "_red" },
        { comment = "|< Also red", kind = ._Unsettled_BraceListItem, text = "_red" },
        { comment = "|< Green", kind = ._Unsettled_BraceListItem, text = "_green" },
    })

    // the outer item and an inner item are told apart by where the comment sits
    expect_docs(t, "|> Outer\nColor :: @.Enum { _red } |< Also outer", {
        { comment = "|> Outer", kind = ._Declaration, text = "Color :: @.Enum { _red }" },
        { comment = "|< Also outer", kind = ._Declaration, text = "Color :: @.Enum { _red }" },
    })

    // declarations inside a block are items too
    expect_docs(t, "f :: @.Proc @block {\n    |> Inner\n    x :: a\n}", {
        { comment = "|> Inner", kind = ._Declaration, text = "x :: a" },
    })

    // code before a `|>` on the same line does not stop it documenting the next item
    expect_docs(t, "x :: a |> Next\ny :: b", {
        { comment = "|> Next", kind = ._Declaration, text = "y :: b" },
    })

    // where several items end at the same token (only after an error), the innermost one is documented
    expect_docs(t, "x :: { _a |< Innermost", {
        { comment = "|< Innermost", kind = ._Unsettled_BraceListItem, text = "_a" },
    }, { { message = "expected `}`, found the end of the file", at = "" } })
}
