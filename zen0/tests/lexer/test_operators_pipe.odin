package zen0__tests__lexer

import "core:testing"

@(test)
test_operators_pipe :: proc(t: ^testing.T) {
    input: string

    // a `|` that starts a comment, a doc comment, a string line or a continuation is never part of an operator, and any other `|` makes the saturating form
    input = "+|-c\n+|^c\n+|>c\n+|<c\n+|\"c\n+|:c\n+|c\n+|=c"
    expect_tokens(t, input, {
        { kind = ._Plus, text = "+" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus, text = "+" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus_Pipe, text = "+|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Plus_Pipe_Equals, text = "+|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "-|-c\n-|^c\n-|>c\n-|<c\n-|\"c\n-|:c\n-|c\n-|=c"
    expect_tokens(t, input, {
        { kind = ._Minus, text = "-" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus, text = "-" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus, text = "-" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus, text = "-" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus, text = "-" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus, text = "-" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus_Pipe, text = "-|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Minus_Pipe_Equals, text = "-|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "*|-c\n*|^c\n*|>c\n*|<c\n*|\"c\n*|:c\n*|c\n*|=c"
    expect_tokens(t, input, {
        { kind = ._Star, text = "*" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star, text = "*" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Pipe, text = "*|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Pipe_Equals, text = "*|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "**|-c\n**|^c\n**|>c\n**|<c\n**|\"c\n**|:c\n**|c\n**|=c"
    expect_tokens(t, input, {
        { kind = ._Star_Star, text = "**" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star, text = "**" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star_Pipe, text = "**|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Star_Star_Pipe_Equals, text = "**|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "/|-c\n/|^c\n/|>c\n/|<c\n/|\"c\n/|:c\n/|c\n/|=c"
    expect_tokens(t, input, {
        { kind = ._Slash, text = "/" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash, text = "/" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash, text = "/" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash, text = "/" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash, text = "/" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash, text = "/" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Pipe, text = "/|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Pipe_Equals, text = "/|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "//|-c\n//|^c\n//|>c\n//|<c\n//|\"c\n//|:c\n//|c\n//|=c"
    expect_tokens(t, input, {
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Comment, text = "|-c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Comment_Doc_File, text = "|^c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Comment_Doc_Next, text = "|>c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Comment_Doc_Prev, text = "|<c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._String_Line, text = "|\"" },
        { kind = ._String_Text, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash, text = "//" },
        { kind = ._Continuation, text = "|:" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash_Pipe, text = "//|" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._Newline, text = "\n" },
        { kind = ._Slash_Slash_Pipe_Equals, text = "//|=" },
        { kind = ._Identifier_Value, text = "c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
