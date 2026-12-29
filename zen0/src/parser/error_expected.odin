package zen0__parser

import "../shared"

// Records that something other than `tokens` or `categories` was found at the next significant token, without consuming
// anything
//
// With `is_past_newlines`, the token found is the first one past any newlines (as it always is where newlines mean
// nothing)
error_expected :: proc(parser: ^Parser, tokens: bit_set[shared.TokenKind] = {}, categories: bit_set[shared.ExpectedCategory] = {}, is_past_newlines := false) {
    assert(tokens != {} || categories != {}, "expected nothing")

    pos := parser.pos
    end := len(parser.significant_indices)

    if end_pos, has_end := parser.end_pos.?; has_end { end = end_pos }

    for (is_past_newlines || parser.is_newline_blind) && pos < end && parser.token_list[parser.significant_indices[pos]].kind == ._Newline { pos += 1 }

    token_index := parser.significant_indices[pos]

    record_error(parser, shared.Diagnostic_Expected { tokens = tokens, categories = categories, token_index = token_index }, token_index)
}
