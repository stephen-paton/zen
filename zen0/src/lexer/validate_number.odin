package zen0__lexer

import "../shared"

// Reports the first problem in the number from `start` to `lexer.pos` (if it has one), reading left to right
//
// A number is a whole part, then an optional `.` and fraction, then an optional scale (`x` and a base, then `p`, an
// optional sign and a power), and every part needs a digit (a `_` must sit between two digits of the same part)
//
// The whole part and the fraction are in the prefix's base (decimal without one), and the scale's base and power are
// always decimal
validate_number :: proc(lexer: ^Lexer, start: int) {
    text := lexer.src[start:lexer.pos]

    part := Part._Whole
    part_base, has_prefix := try_get_base_from_prefix(text).?
    digit_count := 0
    separator_start := -1 // The first `_` of the run since the last digit (or `-1` if there is none)
    x_index := 0
    base_start := 0

    if !has_prefix { part_base = ._Decimal }

    i := has_prefix ? 2 : 0

    for i < len(text) {
        char := text[i]
        pos := shared.ByteOffset(start + i)

        if char == '_' {
            if digit_count == 0 {
                append(&lexer.diagnostics, shared.Diagnostic_NumberSeparator { token_index = lexer.token_index, pos = pos })

                return
            }

            if separator_start == -1 { separator_start = i }

            i += 1

            continue
        }

        if is_digit_of_base(char, part_base) {
            digit_count += 1
            separator_start = -1
            i += 1

            continue
        }

        is_marker := char == '.' || char == 'x' || char == 'X' || char == 'p' || char == 'P'

        if !is_marker {
            append(&lexer.diagnostics, shared.Diagnostic_NumberDigit { token_index = lexer.token_index, pos = pos, base = part_base })

            return
        }

        if separator_start != -1 {
            append(&lexer.diagnostics, shared.Diagnostic_NumberSeparator { token_index = lexer.token_index, pos = shared.ByteOffset(start + separator_start) })

            return
        }

        if digit_count == 0 {
            append(&lexer.diagnostics, shared.Diagnostic_NumberNoDigits { token_index = lexer.token_index, pos = pos, base = part_base })

            return
        }

        switch char {
            case '.':
                if part != ._Whole {
                    append(&lexer.diagnostics, shared.Diagnostic_NumberPoint { token_index = lexer.token_index, pos = pos })

                    return
                }

                part = ._Fraction
            case 'x', 'X':
                if part == ._Base || part == ._Power {
                    append(&lexer.diagnostics, shared.Diagnostic_NumberScaleRepeated { token_index = lexer.token_index, pos = pos })

                    return
                }

                part = ._Base
                part_base = ._Decimal
                x_index = i
                base_start = i + 1
            case 'p', 'P':
                if part == ._Power {
                    append(&lexer.diagnostics, shared.Diagnostic_NumberScaleRepeated { token_index = lexer.token_index, pos = pos })

                    return
                }

                if part != ._Base {
                    append(&lexer.diagnostics, shared.Diagnostic_NumberNoBase { token_index = lexer.token_index, pos = pos })

                    return
                }

                if !is_scale_base_at_least_two(text[base_start:i]) {
                    append(&lexer.diagnostics, shared.Diagnostic_NumberBase { token_index = lexer.token_index, pos = shared.ByteOffset(start + base_start) })

                    return
                }

                part = ._Power

                if i + 1 < len(text) && (text[i + 1] == '+' || text[i + 1] == '-') { i += 1 }
        }

        digit_count = 0
        i += 1
    }

    if separator_start != -1 {
        append(&lexer.diagnostics, shared.Diagnostic_NumberSeparator { token_index = lexer.token_index, pos = shared.ByteOffset(start + separator_start) })
    }
    else if digit_count == 0 {
        append(&lexer.diagnostics, shared.Diagnostic_NumberNoDigits { token_index = lexer.token_index, pos = shared.ByteOffset(lexer.pos), base = part_base })
    }
    else if part == ._Base {
        append(&lexer.diagnostics, shared.Diagnostic_NumberNoPower { token_index = lexer.token_index, pos = shared.ByteOffset(start + x_index) })
    }
}

// A part of a number
@(private="file")
Part :: enum {
    _Whole,    // The digits before any `.`
    _Fraction, // The digits after the `.`
    _Base,     // The scale's base (after `x`)
    _Power,    // The scale's power (after `p` and any sign)
}

// Returns the base from the case-agnostic prefix of `text`, one of `0b`, `0o`, `0d` or `0h` (or `nil` if it has none)
@(private="file")
try_get_base_from_prefix :: proc(text: string) -> (base: Maybe(shared.DigitBase)) {
    if len(text) < 2 || text[0] != '0' { return }

    switch text[1] {
        case 'b', 'B':
            base = ._Binary
        case 'o', 'O':
            base = ._Octal
        case 'd', 'D':
            base = ._Decimal
        case 'h', 'H':
            base = ._Hex
    }

    return
}

// Returns whether `digits`, read as a decimal number (ignoring any `_`), is at least 2
@(private="file")
is_scale_base_at_least_two :: proc(digits: string) -> (is: bool) {
    value_start := -1

    for char, i in transmute([]UTF8Char)digits {
        if char == '_' || (char == '0' && value_start == -1) { continue }

        if value_start == -1 { value_start = i }

        if i > value_start || char >= '2' {
            is = true

            return
        }
    }

    return
}
