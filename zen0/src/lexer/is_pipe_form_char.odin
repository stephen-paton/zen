package zen0__lexer

// Returns whether `char`, after a `|`, makes a comment, a doc comment, a string line or a continuation (`|-`, `|^`,
// `|>`, `|<`, `|"` or `|:`)
is_pipe_form_char :: proc(char: u8) -> (is: bool) {
    is = char == '-' || char == '^' || char == '>' || char == '<' || char == '"' || char == ':'

    return
}
