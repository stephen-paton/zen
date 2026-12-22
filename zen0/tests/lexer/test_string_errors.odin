package zen0__tests__lexer

import "core:testing"

@(test)
test_string_errors :: proc(t: ^testing.T) {
    input: string

    // an inline string that reaches the end of its line
    input = "\"abc"
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "\"abc\nx"
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "\""
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    // a bad escape
    input = "\"\\q\""
    expect_diagnostics(t, input, {
        { message = "`\\q` isn't an escape", token = "\\q", at = "\\q" }
    })
    expect_lossless(t, input)

    input = "\"\\é\""
    expect_diagnostics(t, input, {
        { message = "`\\é` isn't an escape", token = "\\é", at = "\\é" }
    })
    expect_lossless(t, input)

    input = "\"a\\"
    expect_diagnostics(t, input, {
        { message = "`\\` has nothing after it", token = "a\\", at = "\\" },
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "|\"\\"
    expect_diagnostics(t, input, {
        { message = "`\\` has nothing after it", token = "\\", at = "\\" }
    })
    expect_lossless(t, input)

    input = "|\"\\q"
    expect_diagnostics(t, input, {
        { message = "`\\q` isn't an escape", token = "\\q", at = "\\q" }
    })
    expect_lossless(t, input)

    // a bad unicode escape
    input = "\"\\u41\""
    expect_diagnostics(t, input, {
        { message = "`\\u` needs `{` and hex digits", token = "\\u41", at = "\\u41" }
    })
    expect_lossless(t, input)

    input = "\"\\u\""
    expect_diagnostics(t, input, {
        { message = "`\\u` needs `{` and hex digits", token = "\\u", at = "\\u" }
    })
    expect_lossless(t, input)

    input = "\"\\u{12g}\""
    expect_diagnostics(t, input, {
        { message = "expected a hex digit or `}`", token = "\\u{12g}", at = "g}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{1_0}\""
    expect_diagnostics(t, input, {
        { message = "expected a hex digit or `}`", token = "\\u{1_0}", at = "_0}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{41"
    expect_diagnostics(t, input, {
        { message = "expected a hex digit or `}`", token = "\\u{41", at = "" },
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "\"\\u{}\""
    expect_diagnostics(t, input, {
        { message = "`\\u{…}` needs 1 to 6 hex digits", token = "\\u{}", at = "\\u{}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{1234567}\""
    expect_diagnostics(t, input, {
        { message = "`\\u{…}` needs 1 to 6 hex digits", token = "\\u{1234567}", at = "\\u{1234567}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{D800}\""
    expect_diagnostics(t, input, {
        { message = "`\\u{D800}` isn't a Unicode scalar value", token = "\\u{D800}", at = "\\u{D800}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{dfff}\""
    expect_diagnostics(t, input, {
        { message = "`\\u{dfff}` isn't a Unicode scalar value", token = "\\u{dfff}", at = "\\u{dfff}" }
    })
    expect_lossless(t, input)

    input = "\"\\u{110000}\""
    expect_diagnostics(t, input, {
        { message = "`\\u{110000}` isn't a Unicode scalar value", token = "\\u{110000}", at = "\\u{110000}" }
    })
    expect_lossless(t, input)

    // only the first bad escape in a text, but its closing is judged on its own
    input = "\"\\q\\z abc"
    expect_diagnostics(t, input, {
        { message = "`\\q` isn't an escape", token = "\\q\\z abc", at = "\\q\\z abc" },
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "\"\\q\" \"\\z\""
    expect_diagnostics(t, input, {
        { message = "`\\q` isn't an escape", token = "\\q", at = "\\q" },
        { message = "`\\z` isn't an escape", token = "\\z", at = "\\z" }
    })
    expect_lossless(t, input)

    // only the line after `@raw` is raw
    input = "@raw |\"\\q\n|\"\\z"
    expect_diagnostics(t, input, {
        { message = "`\\z` isn't an escape", token = "\\z", at = "\\z" }
    })
    expect_lossless(t, input)

    // a misplaced `@raw`
    input = "@raw x"
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)

    input = "@raw\n\"x\""
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)

    input = "@raw |- c -| \"x\""
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)

    input = "@raw"
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)

    input = "a @raw @raw \"x\""
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)
}
