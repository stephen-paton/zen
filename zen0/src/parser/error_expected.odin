package zen0__parser

import "../shared"

// Records that something other than `tokens` or `categories` was found at the next significant token, without consuming
// anything
error_expected :: proc(parser: ^Parser, tokens: bit_set[shared.TokenKind] = {}, categories: bit_set[shared.ExpectedCategory] = {}) {
    assert(tokens != {} || categories != {}, "expected nothing")

    append(&parser.events, Event_Error { diagnostic = shared.Diagnostic_Expected { tokens = tokens, categories = categories, token_index = parser.significant_indices[parser.pos] } })
}
