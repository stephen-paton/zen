package zen0__lexer

lex_all :: proc(src: string) -> (token_list: [dynamic]Token) {
    lexer := Lexer { src = src }

    for {
        token := next_token(&lexer)
        
        append(&token_list, token)

        if token.kind == ._EOF { break }
    }

    return
}
