package zen0__lexer

// Runs to (and doesn't consume) the end of the line, or to (and does consume) the first encountered `-|` (if a regular line comment)
lex_comment_body :: proc(lexer: ^Lexer, closable: bool) {
    for lexer.pos < len(lexer.src) {
        char := lexer.src[lexer.pos]

        if char == '\n' || (char == '\r' && peek(lexer, 1) == '\n') { return }
        
        if closable && char == '-' && peek(lexer, 1) == '|' {
            lexer.pos += 2
            
            return
        }

        lexer.pos += 1
    }
}
