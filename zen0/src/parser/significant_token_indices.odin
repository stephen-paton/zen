package zen0__parser

import "../shared"

// Indices into `token_list` of the tokens that the parser sees, in order
//
// A run of newlines (with any trivia between them) that ends in `|:` is treated as trivia, along with the `|:`
significant_token_indices :: proc(token_list: []shared.Token) -> (indices: [dynamic]i32) {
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
                if token_list[j].kind == ._Newline { append(&indices, i32(j)) }
            }

            i = end - 1

            continue
        }

        append(&indices, i32(i))
    }

    return
}
