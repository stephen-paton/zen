package zen0__lexer

// Returns whether `char` is a digit of `base` (2, 8, 10 or 16, with hex digits in either case)
is_digit_of_base :: proc(char: u8, base: u8) -> (is: bool) {
    switch base {
        case 2:
            is = char == '0' || char == '1'
        case 8:
            is = char >= '0' && char <= '7'
        case 10:
            is = char >= '0' && char <= '9'
        case 16:
            is = (char >= '0' && char <= '9') || (char >= 'a' && char <= 'f') || (char >= 'A' && char <= 'F')
        case:
            panic("no such number base")
    }

    return
}
