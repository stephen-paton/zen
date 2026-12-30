package zen0__lexer

// Enters a string whose opener is the token being lexed (using any `@raw` waiting for it)
open_string :: proc(lexer: ^Lexer, is_line: bool) {
    append(&lexer.modes, LexerMode_String { opener_index = lexer.token_index, is_line = is_line, is_raw = lexer.raw_index != nil })

    lexer.raw_index = nil
}
