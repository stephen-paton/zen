package zen0__lexer

// Consumes all number characters (letters, digits and `_`, a `.` before a letter or digit, and a `+` or `-` directly
// after a `p`) until any other character or the end of the file
consume_number_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) {
        char := lexer.src[lexer.pos]

        if is_identifier_char(char) {
            lexer.pos += 1

            if (char == 'p' || char == 'P') && (peek(lexer, 0) == '+' || peek(lexer, 0) == '-') { lexer.pos += 1 }
        }
        else if char == '.' && is_identifier_char(peek(lexer, 1)) && peek(lexer, 1) != '_' { lexer.pos += 1 }
        else { return }
    }
}
