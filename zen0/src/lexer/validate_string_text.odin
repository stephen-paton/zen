package zen0__lexer

import "../shared"

// Reports the first bad escape in the string text from `start` to `lexer.pos` (if it has one)
//
// The escapes are `\n`, `\t`, `\r`, `\\`, `\"`, `\@` and `\u{…}` (1 to 6 hex digits, in either case, naming a Unicode
// scalar value)
validate_string_text :: proc(lexer: ^Lexer, start: int) {
    text := lexer.src[start:lexer.pos]

    for i := 0; i < len(text); i += 1 {
        if text[i] != '\\' { continue }

        pos := shared.ByteOffset(start + i)

        if i + 1 >= len(text) {
            append(&lexer.diagnostics, shared.Diagnostic_StringEscape { token_index = lexer.token_index, pos = pos })

            return
        }

        i += 1

        switch text[i] {
            case 'n', 't', 'r', '\\', '"', '@':
                continue
            case 'u':
                if i + 1 >= len(text) || text[i + 1] != '{' {
                    append(&lexer.diagnostics, shared.Diagnostic_StringUnicodeOpener { token_index = lexer.token_index, pos = pos })

                    return
                }

                i += 2

                digits_start := i

                for i < len(text) && is_digit_of_base(text[i], ._Hex) { i += 1 }

                if i >= len(text) || text[i] != '}' {
                    append(&lexer.diagnostics, shared.Diagnostic_StringUnicodeCloser { token_index = lexer.token_index, pos = shared.ByteOffset(start + i) })

                    return
                }

                digit_count := i - digits_start

                if digit_count < 1 || digit_count > 6 {
                    append(&lexer.diagnostics, shared.Diagnostic_StringUnicodeDigits { token_index = lexer.token_index, pos = pos })

                    return
                }

                if !is_scalar_value(text[digits_start:i]) {
                    append(&lexer.diagnostics, shared.Diagnostic_StringUnicodeValue { token_index = lexer.token_index, pos = pos })

                    return
                }
            case:
                append(&lexer.diagnostics, shared.Diagnostic_StringEscape { token_index = lexer.token_index, pos = pos })

                return
        }
    }
}

// Returns whether 1 to 6 hex digits name a Unicode scalar value (at most `10FFFF`, and not a surrogate, `D800` to
// `DFFF`)
@(private="file")
is_scalar_value :: proc(digits: string) -> (is: bool) {
    value := 0

    for char in transmute([]UTF8Char)digits {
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
