package zen0__lexer

token_text :: proc(src: string, t: Token) -> (token_text: string) {
    token_text = src[t.start:(t.start + t.length)]
    
    return
}
