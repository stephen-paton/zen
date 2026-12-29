package zen0__tests__lexer

import "core:testing"

@(test)
test_keyword_kinds :: proc(t: ^testing.T) {
    input: string

    input = "@do @block @if @elif @else @mut"
    expect_tokens(t, input, {
        { kind = ._Keyword_Do, text = "@do" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Block, text = "@block" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_If, text = "@if" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Elif, text = "@elif" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Else, text = "@else" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Mut, text = "@mut" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@and @or @give"
    expect_tokens(t, input, {
        { kind = ._Keyword_And, text = "@and" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Or, text = "@or" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Give, text = "@give" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@loop @while @break @continue"
    expect_tokens(t, input, {
        { kind = ._Keyword_Loop, text = "@loop" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_While, text = "@while" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Break, text = "@break" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_Continue, text = "@continue" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@return"
    expect_tokens(t, input, {
        { kind = ._Keyword_Return, text = "@return" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@for @in"
    expect_tokens(t, input, {
        { kind = ._Keyword_For, text = "@for" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword_In, text = "@in" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a keyword only gets its own kind when the whole name matches
    input = "@d @dox @ifs @el @If"
    expect_tokens(t, input, {
        { kind = ._Keyword, text = "@d" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword, text = "@dox" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword, text = "@ifs" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword, text = "@el" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Keyword, text = "@If" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "@if{"
    expect_tokens(t, input, {
        { kind = ._Keyword_If, text = "@if" },
        { kind = ._Delimiter_Opener_Brace, text = "{" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
