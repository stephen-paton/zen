package zen0__parser

// Returns whether the token at `pos` is a closer that matches no opener
is_stray_closer :: proc(parser: ^Parser, pos: int) -> (is: bool) {
    is = pos < len(parser.significant_indices) && parser.token_list[parser.significant_indices[pos]].kind in DELIMITER_CLOSERS && parser.closers[pos] < 0

    return
}
