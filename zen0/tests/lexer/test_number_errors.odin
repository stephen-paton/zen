package zen0__tests__lexer

import "core:testing"

@(test)
test_number_errors :: proc(t: ^testing.T) {
    input: string

    // a character that isn't a digit of its part's base
    input = "0b102"
    expect_diagnostics(t, input, {
        { message = "`2` isn't a binary digit", number = "0b102", at = "2" }
    })
    expect_lossless(t, input)

    input = "0o8"
    expect_diagnostics(t, input, {
        { message = "`8` isn't an octal digit", number = "0o8", at = "8" }
    })
    expect_lossless(t, input)

    input = "0hffg"
    expect_diagnostics(t, input, {
        { message = "`g` isn't a hex digit", number = "0hffg", at = "g" }
    })
    expect_lossless(t, input)

    input = "0hff.abs"
    expect_diagnostics(t, input, {
        { message = "`s` isn't a hex digit", number = "0hff.abs", at = "s" }
    })
    expect_lossless(t, input)

    input = "1_red"
    expect_diagnostics(t, input, {
        { message = "`r` isn't a decimal digit", number = "1_red", at = "red" }
    })
    expect_lossless(t, input)

    input = "1.foo"
    expect_diagnostics(t, input, {
        { message = "`f` isn't a decimal digit", number = "1.foo", at = "foo" }
    })
    expect_lossless(t, input)

    input = "1e9"
    expect_diagnostics(t, input, {
        { message = "`e` isn't a decimal digit", number = "1e9", at = "e9" }
    })
    expect_lossless(t, input)

    input = "1z"
    expect_diagnostics(t, input, {
        { message = "`z` isn't a decimal digit", number = "1z", at = "z" }
    })
    expect_lossless(t, input)

    input = "0h1x2pa"
    expect_diagnostics(t, input, {
        { message = "`a` isn't a decimal digit", number = "0h1x2pa", at = "a" }
    })
    expect_lossless(t, input)

    input = "0h1xap2"
    expect_diagnostics(t, input, {
        { message = "`a` isn't a decimal digit", number = "0h1xap2", at = "ap2" }
    })
    expect_lossless(t, input)

    // a `_` that isn't between two digits
    input = "1_"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1_", at = "_" }
    })
    expect_lossless(t, input)

    input = "1__"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1__", at = "__" }
    })
    expect_lossless(t, input)

    input = "1_.5"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1_.5", at = "_.5" }
    })
    expect_lossless(t, input)

    input = "1.5_x2p3"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1.5_x2p3", at = "_x2p3" }
    })
    expect_lossless(t, input)

    input = "0h_ff"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "0h_ff", at = "_ff" }
    })
    expect_lossless(t, input)

    input = "1x_10p6"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1x_10p6", at = "_10p6" }
    })
    expect_lossless(t, input)

    input = "1x10_p6"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1x10_p6", at = "_p6" }
    })
    expect_lossless(t, input)

    input = "1x10p_6"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1x10p_6", at = "_6" }
    })
    expect_lossless(t, input)

    input = "1x10p-_6"
    expect_diagnostics(t, input, {
        { message = "`_` must be between two digits", number = "1x10p-_6", at = "_6" }
    })
    expect_lossless(t, input)

    // a part with no digits
    input = "0h"
    expect_diagnostics(t, input, {
        { message = "expected a hex digit after `0h`", number = "0h", at = "" }
    })
    expect_lossless(t, input)

    input = "0B"
    expect_diagnostics(t, input, {
        { message = "expected a binary digit after `0B`", number = "0B", at = "" }
    })
    expect_lossless(t, input)

    input = "0h.5"
    expect_diagnostics(t, input, {
        { message = "expected a hex digit after `0h`", number = "0h.5", at = ".5" }
    })
    expect_lossless(t, input)

    input = "0dx10p5"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `0d`", number = "0dx10p5", at = "x10p5" }
    })
    expect_lossless(t, input)

    input = "1x"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `x`", number = "1x", at = "" }
    })
    expect_lossless(t, input)

    input = "1xp5"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `x`", number = "1xp5", at = "p5" }
    })
    expect_lossless(t, input)

    input = "1X"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `X`", number = "1X", at = "" }
    })
    expect_lossless(t, input)

    input = "1x10p"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `p`", number = "1x10p", at = "" }
    })
    expect_lossless(t, input)

    input = "1x10P"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `P`", number = "1x10P", at = "" }
    })
    expect_lossless(t, input)

    input = "1x10p-"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `p-`", number = "1x10p-", at = "" }
    })
    expect_lossless(t, input)

    input = "1x10P+"
    expect_diagnostics(t, input, {
        { message = "expected a decimal digit after `P+`", number = "1x10P+", at = "" }
    })
    expect_lossless(t, input)

    // a scale with no power
    input = "4x5"
    expect_diagnostics(t, input, {
        { message = "`x5` needs `p` and a power", number = "4x5", at = "x5" }
    })
    expect_lossless(t, input)

    input = "1X1_0"
    expect_diagnostics(t, input, {
        { message = "`X1_0` needs `p` and a power", number = "1X1_0", at = "X1_0" }
    })
    expect_lossless(t, input)

    // a power with no base
    input = "4p3"
    expect_diagnostics(t, input, {
        { message = "`p` needs `x` and a base before it", number = "4p3", at = "p3" }
    })
    expect_lossless(t, input)

    input = "0h1.8p3"
    expect_diagnostics(t, input, {
        { message = "`p` needs `x` and a base before it", number = "0h1.8p3", at = "p3" }
    })
    expect_lossless(t, input)

    input = "1.5P3"
    expect_diagnostics(t, input, {
        { message = "`P` needs `x` and a base before it", number = "1.5P3", at = "P3" }
    })
    expect_lossless(t, input)

    // a second point, or a point in the scale
    input = "1.5.6"
    expect_diagnostics(t, input, {
        { message = "a number has at most one point, before any scale", number = "1.5.6", at = ".6" }
    })
    expect_lossless(t, input)

    input = "1x2.5p3"
    expect_diagnostics(t, input, {
        { message = "a number has at most one point, before any scale", number = "1x2.5p3", at = ".5p3" }
    })
    expect_lossless(t, input)

    input = "1x10p1.5"
    expect_diagnostics(t, input, {
        { message = "a number has at most one point, before any scale", number = "1x10p1.5", at = ".5" }
    })
    expect_lossless(t, input)

    // a second scale
    input = "4x5x6"
    expect_diagnostics(t, input, {
        { message = "a number has at most one scale", number = "4x5x6", at = "x6" }
    })
    expect_lossless(t, input)

    input = "1x2p3x10p2"
    expect_diagnostics(t, input, {
        { message = "a number has at most one scale", number = "1x2p3x10p2", at = "x10p2" }
    })
    expect_lossless(t, input)

    input = "1x2p3p4"
    expect_diagnostics(t, input, {
        { message = "a number has at most one scale", number = "1x2p3p4", at = "p4" }
    })
    expect_lossless(t, input)

    // a scale's base below 2
    input = "1x1p5"
    expect_diagnostics(t, input, {
        { message = "a scale's base must be at least 2", number = "1x1p5", at = "1p5" }
    })
    expect_lossless(t, input)

    input = "1x0p-1"
    expect_diagnostics(t, input, {
        { message = "a scale's base must be at least 2", number = "1x0p-1", at = "0p-1" }
    })
    expect_lossless(t, input)

    input = "1x0_01p5"
    expect_diagnostics(t, input, {
        { message = "a scale's base must be at least 2", number = "1x0_01p5", at = "0_01p5" }
    })
    expect_lossless(t, input)

    // only the first problem in a number
    input = "0b1_2_"
    expect_diagnostics(t, input, {
        { message = "`2` isn't a binary digit", number = "0b1_2_", at = "2_" }
    })
    expect_lossless(t, input)

    input = "1.5.6x5"
    expect_diagnostics(t, input, {
        { message = "a number has at most one point, before any scale", number = "1.5.6x5", at = ".6x5" }
    })
    expect_lossless(t, input)

    // each number is judged on its own
    input = "a 0b2 b 1_"
    expect_diagnostics(t, input, {
        { message = "`2` isn't a binary digit", number = "0b2", at = "2" },
        { message = "`_` must be between two digits", number = "1_", at = "_" }
    })
    expect_lossless(t, input)
}
