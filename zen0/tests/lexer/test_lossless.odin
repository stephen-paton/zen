package zen0__tests__lexer

import "core:testing"

@(test)
test_lossless :: proc(t: ^testing.T) {
    lossless_inputs := []string {
        "",
        "   \t",
        "\n",
        "\r\n",
        "\r",
        "|- hi",
        "|- hi -|x",
        "|- a\nb",
        "|- a\r\n",
        "|-|",
        "|--|",
        "|- a |- b -| c",
        "|> a -| b",
        "|> |---|---|",
        "|< x",
        "|^ x",
        "|",
        "é",
        "\xff",
        "|:",
        "|::",
        "|:-c",
        "a\n|: b",
        "MyEnum",
        "Ab$",
        "Abé",
        "A|- c",
    }

    for src in lossless_inputs { expect_lossless(t, src) }
}
