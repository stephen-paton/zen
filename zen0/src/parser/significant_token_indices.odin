package zen0__parser

import "../shared"

// Returns the indices into `token_list` of the tokens that the parser sees, in order
//
// A run of newlines (with any trivia between them) that ends in `|:` is treated as trivia, along with the `|:`
//
// A run of newlines that ends where a `|"` line starts is treated as trivia too (the line continues the one before it,
// so a string can run across lines)
//
// A `@raw` that isn't directly before a string is treated as trivia (the lexer has reported it)
significant_token_indices :: proc(token_list: []shared.Token) -> (indices: [dynamic]i32) {
    for i := 0; i < len(token_list); i += 1 {
        kind := token_list[i].kind

        if is_trivia(kind) { continue }

        if kind == ._Keyword_Raw && !is_raw_placed(token_list, i) { continue }

        if kind == ._Newline {
            end := i + 1

            for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline) { end += 1 }

            if end < len(token_list) && token_list[end].kind == ._Continuation {
                i = end

                continue
            }

            if end < len(token_list) && starts_string_line(token_list, end) {
                i = end - 1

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
