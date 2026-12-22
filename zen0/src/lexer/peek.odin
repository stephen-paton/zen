package zen0__lexer

// Returns the character at `pos + offset` (or `0` if `pos + offset` exceeds bounds of the lexer's `src`)
peek :: proc(lexer: ^Lexer, offset: int) -> (char: u8 = 0) {
    i := lexer.pos + offset

    if i < len(lexer.src) { char = lexer.src[i] }

    return
}
 