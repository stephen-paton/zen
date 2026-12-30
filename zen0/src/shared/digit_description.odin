package zen0__shared

// Returns how a digit of `base` reads in a message
digit_description :: proc(base: DigitBase) -> (description: string) {
    switch base {
        case ._Binary:
            description = "a binary digit"
        case ._Octal:
            description = "an octal digit"
        case ._Decimal:
            description = "a decimal digit"
        case ._Hex:
            description = "a hex digit"
    }

    return
}
