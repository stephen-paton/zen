package zen0__parser

import "../shared"

// Returns whether the significant token `offset` past the next one (as `peek` counts) is a closer that ends nothing
//
// Inside a matched bracket only its own closer ends anything, and a closer of any other kind there is a stray (a closer
// of its own kind before it would have matched an opener inside it, which is parsed or skipped whole)
is_at_ignored_closer :: proc(parser: ^Parser, offset := 0) -> (is: bool) {
    closer, has_closer := parser.closer_pos.?

    if !has_closer { return }

    kind := peek(parser, offset)
    own := parser.token_list[parser.significant_indices[closer]].kind

    is = kind in bit_set[shared.TokenKind] { ._Paren_Close, ._Bracket_Close, ._Brace_Close } && kind != own

    return
}
