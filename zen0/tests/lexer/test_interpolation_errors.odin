package zen0__tests__lexer

import "core:testing"

@(test)
test_interpolation_errors :: proc(t: ^testing.T) {
    input: string

    // an interpolation that reaches the end of its line
    input = "\"@(a"
    expect_diagnostics(t, input, {
        { message = "`@(` has no closing `)`", token = "@(", at = "@(" }
    })
    expect_lossless(t, input)

    input = "\"@(f(a)"
    expect_diagnostics(t, input, {
        { message = "`@(` has no closing `)`", token = "@(", at = "@(" }
    })
    expect_lossless(t, input)

    input = "|\"x @(a"
    expect_diagnostics(t, input, {
        { message = "`@(` has no closing `)`", token = "@(", at = "@(" }
    })
    expect_lossless(t, input)

    // a `|"` line is closed by the end of its line, so the interpolation around it is what is left open
    input = "\"@(|\"b)\""
    expect_diagnostics(t, input, {
        { message = "`@(` has no closing `)`", token = "@(", at = "@(" }
    })
    expect_lossless(t, input)

    // only the innermost thing left open is reported
    input = "|\"@(\"b"
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    input = "\"@(a)"
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    // a `"` inside an interpolation opens a string, even one meant to close the string around it
    input = "\"@(f(x)\""
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    // everything is closed at the end of a line, so the next line is code
    input = "\"@(a\nb)\""
    expect_diagnostics(t, input, {
        { message = "`@(` has no closing `)`", token = "@(", at = "@(" },
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    // a raw string has no interpolation to leave open
    input = "@raw \"@(x"
    expect_diagnostics(t, input, {
        { message = "string has no closing `\"`", token = "\"", at = "\"" }
    })
    expect_lossless(t, input)

    // text after an interpolation is judged on its own
    input = "\"\\q @(a) \\z\""
    expect_diagnostics(t, input, {
        { message = "`\\q` isn't an escape", token = "\\q ", at = "\\q " },
        { message = "`\\z` isn't an escape", token = " \\z", at = "\\z" }
    })
    expect_lossless(t, input)

    // a `@raw` that closes an interpolation is misplaced
    input = "\"@(@raw)\""
    expect_diagnostics(t, input, {
        { message = "`@raw` must come directly before a string", token = "@raw", at = "@raw" }
    })
    expect_lossless(t, input)
}
