package zen0__parser

import "../shared"

// Records `diagnostic`, found at the token at `token_index` (unless that token is at or before the token of the last
// error recorded)
record_error :: proc(parser: ^Parser, diagnostic: shared.Diagnostic, token_index: shared.TokenIndex) {
    if last_index, is_recorded := parser.last_recorded_error_token_index.?; is_recorded && token_index <= last_index {
        // an error at a newline is the only one that can be reported after an error at a later token
        ensure(token_index == last_index || parser.token_list[token_index].kind == ._Newline, "dropped an error before the last recorded one, at a token that is not a newline")
        return
    }

    parser.last_recorded_error_token_index = token_index
    append(&parser.diagnostics, diagnostic)
}
