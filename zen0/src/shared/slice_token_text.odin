package zen0__shared

// Returns the source text of the token at `token_index`
slice_token_text :: proc(src: string, token_list: []Token, token_index: TokenIndex) -> (token_text: string) {
    start := token_list[token_index].start
    end := token_index + 1 < TokenIndex(len(token_list)) ? token_list[token_index + 1].start : start

    token_text = src[start:end]

    return
}
