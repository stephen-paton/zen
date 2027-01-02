package zen0__parser

import "../shared"

// Returns whether the `@raw` at `index` comes directly before a string (with only spaces or tabs between, as the lexer
// requires)
is_raw_before_string :: proc(token_list: []shared.Token, index: shared.TokenIndex) -> (is: bool) {
    next := index + 1

    for token_list[next].kind == ._Whitespace { next += 1 }

    is = token_list[next].kind == ._String_Opener || token_list[next].kind == ._String_Line

    return
}
