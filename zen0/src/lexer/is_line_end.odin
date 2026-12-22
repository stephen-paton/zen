package zen0__lexer

// Returns whether the lexer is at the end of a line (a `\n` or `\r\n`) or the end of the file
is_line_end :: proc(lexer: ^Lexer) -> (is: bool) {
    is = lexer.pos >= len(lexer.src) || lexer.src[lexer.pos] == '\n' || (lexer.src[lexer.pos] == '\r' && peek(lexer, 1) == '\n')

    return
}
