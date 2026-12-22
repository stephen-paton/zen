package zen0__lexer

// Returns whether the decimal digits of a scale's base (with any `_`) are at least 2
is_scale_base_valid :: proc(digits: string) -> (is: bool) {
    value_start := -1

    for char, i in transmute([]u8)digits {
        if char == '_' || (char == '0' && value_start == -1) { continue }

        if value_start == -1 { value_start = i }

        if i > value_start || char >= '2' {
            is = true

            return
        }
    }

    return
}
