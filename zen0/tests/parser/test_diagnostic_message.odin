package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_diagnostic_message :: proc(t: ^testing.T) {
    expect_message(t, "a", parser.Problem_Expected { tokens = { ._Brace_Close } }, "expected `}`, found `a`")
    expect_message(t, "}", parser.Problem_Expected { categories = { ._Expression } }, "expected an expression, found `}`")

    // the last two are joined by "or", and any others by commas
    expect_message(t, "a", parser.Problem_Expected { tokens = { ._Comma, ._Brace_Close } }, "expected `,` or `}`, found `a`")
    expect_message(t, "}", parser.Problem_Expected { tokens = { ._Comma, ._Paren_Close } }, "expected `,` or `)`, found `}`")
    expect_message(t, "a", parser.Problem_Expected { tokens = { ._Dot, ._Colon, ._Equals } }, "expected `.`, `:` or `=`, found `a`")

    // categories come before tokens, and each comes in the order of its enum
    expect_message(t, "}", parser.Problem_Expected { tokens = { ._Equals, ._Colon }, categories = { ._Type } }, "expected a type, `:` or `=`, found `}`")

    // a newline and the end of the file are described, not quoted
    expect_message(t, "\n", parser.Problem_Expected { tokens = { ._Colon } }, "expected `:`, found a newline")
    expect_message(t, "", parser.Problem_Expected { tokens = { ._Brace_Close } }, "expected `}`, found the end of the file")
    expect_message(t, "|> Nothing next", parser.Problem_DocOrphan {}, "doc comment has nothing to document")
    expect_message(t, "|^ Too late", parser.Problem_DocFileLate {}, "a file doc comment must come before the first item")
}
