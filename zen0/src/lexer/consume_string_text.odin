package zen0__lexer

// Consumes a string's text until the end of the line (or the file), or until the `"` that closes an inline string
//
// Outside a raw string, a `\` and the char after it are consumed together, so `\"` doesn't close the string
consume_string_text :: proc(lexer: ^Lexer, mode: LexerMode_String) {
    for !is_line_end(lexer) {
        char := lexer.src[lexer.pos]

        if !mode.is_line && char == '"' { return }

        lexer.pos += 1

        if !mode.is_raw && char == '\\' && !is_line_end(lexer) { lexer.pos += 1 }
    }
}
