package zen0__parser

import "../shared"

// Records `diagnostic`, found at the token at `token_index`, unless that token is at or before the token of the last
// error reported
record_error :: proc(parser: ^Parser, diagnostic: shared.Diagnostic, token_index: shared.TokenIndex) {
    if last_index, is_reported := parser.last_reported_error_token_index.?; is_reported && token_index <= last_index {
        // An error at a newline is the only one that can be reported after an error at a later token
        assert(token_index == last_index || parser.token_list[token_index].kind == ._Newline, "dropped an error before the last reported one, at a token that is not a newline")
        return
    }

    parser.last_reported_error_token_index = token_index
    append(&parser.events, Event_Error { diagnostic = diagnostic })
}
