package zen0__lexer

// Returns whether `char` is an identifier character (`[A-Za-z0-9_]`)
is_identifier_char :: proc(char: UTF8Char) -> (is: bool) {
    is = (char >= 'A' && char <= 'Z') || (char >= 'a' && char <= 'z') || (char >= '0' && char <= '9') || char == '_'

    return
}
