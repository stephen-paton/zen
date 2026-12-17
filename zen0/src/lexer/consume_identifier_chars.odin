package zen0__lexer

// Consumes all identifier (`[A-Za-z0-9_]`) chars until the next non-identifier char or the end of the file
consume_identifier_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) && is_identifier_char(lexer.src[lexer.pos]) { lexer.pos += 1 }
}
