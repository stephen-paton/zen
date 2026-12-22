package zen0__lexer

// Returns whether 1 to 6 hex digits name a Unicode scalar value (at most `10FFFF`, and not a surrogate, `D800` to
// `DFFF`)
is_scalar_value :: proc(digits: string) -> (is: bool) {
    value := 0

    for char in transmute([]u8)digits {
        digit := 0

        switch char {
            case '0'..='9':
                digit = int(char - '0')
            case 'a'..='f':
                digit = int(char - 'a') + 10
            case 'A'..='F':
                digit = int(char - 'A') + 10
        }

        value = value * 16 + digit
    }

    is = value <= 0x10FFFF && (value < 0xD800 || value > 0xDFFF)

    return
}
