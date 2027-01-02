package zen0__lexer

import "../shared"

// Returns whether `char` is a digit of `base` (with hex digits in either case)
is_digit_of_base :: proc(char: UTF8Char, base: shared.DigitBase) -> (is: bool) {
    switch base {
        case ._Binary:
            is = char == '0' || char == '1'
        case ._Octal:
            is = char >= '0' && char <= '7'
        case ._Decimal:
            is = char >= '0' && char <= '9'
        case ._Hex:
            is = (char >= '0' && char <= '9') || (char >= 'a' && char <= 'f') || (char >= 'A' && char <= 'F')
    }

    return
}
