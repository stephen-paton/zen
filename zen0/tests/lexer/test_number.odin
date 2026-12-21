package zen0__tests__lexer

import "core:testing"

@(test)
test_number :: proc(t: ^testing.T) {
    input: string

    input = "0"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "123"
    expect_tokens(t, input, {
        { kind = ._Number, text = "123" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1_000"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1_000" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1__000"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1__000" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "007"
    expect_tokens(t, input, {
        { kind = ._Number, text = "007" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // every prefix, in either case
    input = "0b1010"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0b1010" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0B1010"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0B1010" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0o17"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0o17" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0d99"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0d99" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0hff"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0hff" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0HDeadBeef"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0HDeadBeef" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0hf_1"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0hf_1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a fraction in every base
    input = "1.5"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1.5" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0h1.8"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0h1.8" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0hff.ab"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0hff.ab" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0b1.1"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0b1.1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0o1.4"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0o1.4" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a scale in every base, with the base and power in decimal
    input = "1.5x10p6"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1.5x10p6" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0h1.8x2p3"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0h1.8x2p3" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0b1.1x2p-2"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0b1.1x2p-2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1x10p+9"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1x10p+9" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1X10P6"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1X10P6" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1x3p4"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1x3p4" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1x02p3"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1x02p3" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1_000x1_000p1_000"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1_000x1_000p1_000" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // `0x` isn't a prefix, so this is 0 scaled
    input = "0x10p5"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0x10p5" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a `.` joins only before a letter or digit
    input = "1."
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Dot, text = "." },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1..5"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Dot, text = "." },
        { kind = ._Dot, text = "." },
        { kind = ._Number, text = "5" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1._5"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Variant, text = "_5" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "(0hff).abs"
    expect_tokens(t, input, {
        { kind = ._Paren_Open, text = "(" },
        { kind = ._Number, text = "0hff" },
        { kind = ._Paren_Close, text = ")" },
        { kind = ._Dot, text = "." },
        { kind = ._Identifier_Value, text = "abs" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // a sign joins only directly after a `p`
    input = "1x10p-3-4"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1x10p-3" },
        { kind = ._Unknown, text = "-" },
        { kind = ._Number, text = "4" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "0h1e-3"
    expect_tokens(t, input, {
        { kind = ._Number, text = "0h1e" },
        { kind = ._Unknown, text = "-" },
        { kind = ._Number, text = "3" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1+2"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Unknown, text = "+" },
        { kind = ._Number, text = "2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    // anything else ends the number
    input = "1 2"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Number, text = "2" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1|- c"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Comment, text = "|- c" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "1é"
    expect_tokens(t, input, {
        { kind = ._Number, text = "1" },
        { kind = ._Unknown, text = "é" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)

    input = "a1 _1"
    expect_tokens(t, input, {
        { kind = ._Identifier_Value, text = "a1" },
        { kind = ._Whitespace, text = " " },
        { kind = ._Identifier_Variant, text = "_1" },
        { kind = ._EOF, text = "" }
    })
    expect_lossless(t, input)
}
