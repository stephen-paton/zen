package zen0__parser

import "../shared"

// Returns whether the token at `pos` is a closer that matches no opener
is_stray_closer :: proc(parser: ^Parser, pos: shared.SignificantTokenIndex) -> (is: bool) {
    is = pos < shared.SignificantTokenIndex(len(parser.significant_token_indices)) && parser.token_list[parser.significant_token_indices[pos]].kind in DELIMITER_CLOSERS && parser.matched_delimiter_indices[pos] == SIGNIFICANT_TOKEN_INDEX_NONE

    return
}
