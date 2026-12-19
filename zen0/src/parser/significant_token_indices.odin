package zen0__parser

import "../lexer"

// Indices into `token_list` of the tokens that the parser sees, in order
//
// A run of newlines (with any trivia between them) that ends in `|:` is treated as trivia, along with the `|:`
significant_token_indices :: proc(token_list: []lexer.Token) -> (indices: [dynamic]int) {
    for i := 0; i < len(token_list); i += 1 {
        kind := token_list[i].kind

        if is_trivia(kind) { continue }

        if kind == ._Newline {
            end := i + 1

            for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline) { end += 1 }

            if end < len(token_list) && token_list[end].kind == ._Continuation {
                i = end

                continue
            }

            for j in i..<end {
                if token_list[j].kind == ._Newline { append(&indices, j) }
            }

            i = end - 1

            continue
        }

        append(&indices, i)
    }

    return
}
