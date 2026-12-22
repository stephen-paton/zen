package zen0__lexer

// Consumes all whitespace (`[ \t]`) characters until the next non-whitespace character or the end of the file
consume_whitespace_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) && (lexer.src[lexer.pos] == ' ' || lexer.src[lexer.pos] == '\t') { lexer.pos += 1 }
}
