package zen0__parser

import "../shared"

// Records that something other than `tokens` or `categories` was found at the next significant token, without consuming
// anything
//
// Where newlines mean nothing, the token found is the first one past any newlines
//
// A closer found that matches no opener is reported as that instead, whatever was expected (it is the fault there)
record_expected :: proc(parser: ^Parser, tokens: bit_set[shared.TokenKind] = {}, categories: bit_set[shared.ExpectedCategory] = {}) {
    ensure(tokens != {} || categories != {}, "expected nothing")

    pos := parser.pos
    end := shared.SignificantTokenIndex(len(parser.significant_token_indices))

    if end_pos, has_end := parser.end_pos.?; has_end { end = end_pos }

    for parser.is_ignoring_newlines && pos < end && parser.token_list[parser.significant_token_indices[pos]].kind == ._Newline { pos += 1 }

    token_index := parser.significant_token_indices[pos]

    if is_stray_closer(parser, pos) { record_error(parser, shared.Diagnostic_DelimiterUnopened { token_index = token_index }, token_index) }
    else { record_error(parser, shared.Diagnostic_Expected { tokens = tokens, categories = categories, token_index = token_index }, token_index) }
}
