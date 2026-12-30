package zen0__parser

import "../shared"

// Records `diagnostic`, found at the token at `token_index`, unless that token already has a diagnostic (the first
// diagnostic at a token explains it, and any after it there would only follow from it)
record_error :: proc(parser: ^Parser, diagnostic: shared.Diagnostic, token_index: shared.TokenIndex) {
    for reported in parser.error_token_indices {
        if reported == token_index { return }
    }

    append(&parser.error_token_indices, token_index)
    append(&parser.events, Event_Error { diagnostic = diagnostic })
}
