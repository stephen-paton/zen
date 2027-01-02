package zen0__tests__parser

import "core:testing"

import "../../src/lexer"
import "../../src/shared"

@(test)
test_format_diagnostic_message :: proc(t: ^testing.T) {
    expect_message(t, "a", shared.Diagnostic_Expected { tokens = { ._Delimiter_Closer_Brace }, token_index = 0 }, "expected `}`, found `a`")
    expect_message(t, "}", shared.Diagnostic_Expected { categories = { ._Expression }, token_index = 0 }, "expected an expression, found `}`")

    // the last two are joined by "or", and any others by commas
    expect_message(t, "a", shared.Diagnostic_Expected { tokens = { ._Comma, ._Delimiter_Closer_Brace }, token_index = 0 }, "expected `,` or `}`, found `a`")
    expect_message(t, "}", shared.Diagnostic_Expected { tokens = { ._Comma, ._Delimiter_Closer_Paren }, token_index = 0 }, "expected `,` or `)`, found `}`")
    expect_message(t, "a", shared.Diagnostic_Expected { tokens = { ._Dot, ._Colon, ._Equals }, token_index = 0 }, "expected `.`, `:` or `=`, found `a`")

    // categories come before tokens, and each comes in the order of its enum
    expect_message(t, "}", shared.Diagnostic_Expected { tokens = { ._Equals, ._Colon }, categories = { ._Type }, token_index = 0 }, "expected a type, `:` or `=`, found `}`")

    // a newline and the end of the file are described, not quoted
    expect_message(t, "\n", shared.Diagnostic_Expected { tokens = { ._Colon }, token_index = 0 }, "expected `:`, found a newline")
    expect_message(t, "", shared.Diagnostic_Expected { tokens = { ._Delimiter_Closer_Brace }, token_index = 0 }, "expected `}`, found the end of the file")
    expect_message(t, "|> Nothing next", shared.Diagnostic_DocOrphan { token_index = 0 }, "doc comment has nothing to document")
    expect_message(t, "|^ Too late", shared.Diagnostic_DocFileLate { token_index = 0 }, "a file doc comment must come before the first declaration")

    // an unclosed opener names the closer it lacks
    expect_message(t, "(", shared.Diagnostic_DelimiterUnclosed { token_index = 0 }, "`(` has no closing `)`")
    expect_message(t, "{", shared.Diagnostic_DelimiterUnclosed { token_index = 0 }, "`{` has no closing `}`")
    expect_message(t, "[", shared.Diagnostic_DelimiterUnclosed { token_index = 0 }, "`[` has no closing `]`")

    // and a stray closer names the opener it lacks
    expect_message(t, ")", shared.Diagnostic_DelimiterUnopened { token_index = 0 }, "`)` has no opening `(`")
    expect_message(t, "}", shared.Diagnostic_DelimiterUnopened { token_index = 0 }, "`}` has no opening `{`")
    expect_message(t, "]", shared.Diagnostic_DelimiterUnopened { token_index = 0 }, "`]` has no opening `[`")
}

// Expects `diagnostic`, over the tokens of `src`, to read as exactly `expected`
@(private="file")
expect_message :: proc(t: ^testing.T, src: string, diagnostic: shared.Diagnostic, expected: string, loc := #caller_location) {
    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    message := shared.format_diagnostic_message(diagnostic, src, token_list[:])
    defer delete(message)

    testing.expect_value(t, message, expected, loc)
}
