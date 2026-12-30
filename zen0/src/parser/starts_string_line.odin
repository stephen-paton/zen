package zen0__parser

import "../shared"

// Returns whether a `|"` line starts at `index` (its `|"`, or a `@raw` directly before it)
starts_string_line :: proc(token_list: []shared.Token, index: shared.TokenIndex) -> (is: bool) {
    next := index

    if token_list[next].kind == ._Keyword_Raw {
        next += 1

        for token_list[next].kind == ._Whitespace { next += 1 }
    }

    is = token_list[next].kind == ._String_Line

    return
}
