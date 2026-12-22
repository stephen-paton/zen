package zen0__shared

// Returns how a digit of `base` reads in a message
digit_description :: proc(base: u8) -> (description: string) {
    switch base {
        case 2:
            description = "a binary digit"
        case 8:
            description = "an octal digit"
        case 10:
            description = "a decimal digit"
        case 16:
            description = "a hex digit"
        case:
            panic("no such number base")
    }

    return
}
