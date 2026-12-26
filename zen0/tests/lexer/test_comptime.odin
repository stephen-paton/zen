package zen0__tests__lexer

import "core:testing"

@(test)
test_comptime :: proc(t: ^testing.T) {
    input: string

    input = "$T"
    expect_tokens(t, input, {
        { kind = ._Comptime_Type, text = "$T" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$Key_2"
    expect_tokens(t, input, {
        { kind = ._Comptime_Type, text = "$Key_2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$n"
    expect_tokens(t, input, {
        { kind = ._Comptime_Value, text = "$n" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$count9"
    expect_tokens(t, input, {
        { kind = ._Comptime_Value, text = "$count9" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$_search"
    expect_tokens(t, input, {
        { kind = ._Comptime_Label, text = "$_search" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a label is `$` and a variant identifier, so the same characters follow its `_`
    input = "$_1"
    expect_tokens(t, input, {
        { kind = ._Comptime_Label, text = "$_1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$__"
    expect_tokens(t, input, {
        { kind = ._Comptime_Label, text = "$__" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a malformed `$` run is one unknown token, however long
    input = "$"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "$" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$_"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "$_" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$9x"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "$9x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // the name must follow the `$` directly
    input = "$ T"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "$" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Type, text = "T" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$T.x"
    expect_tokens(t, input, {
        { kind = ._Comptime_Type, text = "$T" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "x" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a$_l"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a" },
        { kind = ._Comptime_Label, text = "$_l" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "$$a"
    expect_tokens(t, input, {
        { kind = ._Unknown, text = "$" },
        { kind = ._Comptime_Value, text = "$a" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
