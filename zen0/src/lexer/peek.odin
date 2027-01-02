package zen0__lexer

// Returns the character at the `offset` from the lexer's current `pos` (or `0` if beyond the end of `src`)
peek :: proc(lexer: ^Lexer, offset: int) -> (char: UTF8Char = 0) {
    i := lexer.pos + offset

    if i < len(lexer.src) { char = lexer.src[i] }

    return
}
 