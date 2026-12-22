package zen0__shared

// Returns the source text of `t`
token_text :: proc(src: string, t: Token) -> (token_text: string) {
    token_text = src[t.start:(t.start + t.length)]

    return
}
