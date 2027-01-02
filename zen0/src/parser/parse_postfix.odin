package zen0__parser

// Parses a primary followed by any number of postfix steps (`.name`, `( list items )` or `[ list items ]`)
//
// A `(` after a value is a call (`f(x)`), and a `(` after a type is left for `parse_expression` (as the value of a
// construction)
//
// A `[` after a type applies it (`Slice[I32]`, itself a type), and a `[` after a value is left for whatever follows the
// expression
//
// A `(` or `[` after anything that may be either begins an `_Unsettled_Postfix`, which takes every postfix step after
// it without grouping them
parse_postfix :: proc(parser: ^Parser) -> (finished: FinishedMarker, shape: ExpressionShape, is_intact: bool) {
    finished, shape, is_intact = parse_primary(parser)

    if !is_intact { return }

    for {
        if is_at(parser, ._Dot) {
            access := start_parent_node(parser, finished)

            shape = parse_member_step(parser)

            finished = finish_node(parser, access, ._MemberAccess)
        }
        else if (is_at(parser, ._Delimiter_Opener_Paren) || is_at(parser, ._Delimiter_Opener_Bracket)) && shape == ._Unsettled {
            unsettled := start_parent_node(parser, finished)

            for {
                if is_at(parser, ._Delimiter_Opener_Paren) {
                    parens := start_node(parser)

                    parse_list_items(parser, ._Delimiter_Closer_Paren, ._Unsettled_ParenListItem, ._ListItem)

                    _ = finish_node(parser, parens, ._Unsettled_Parens)
                }
                else if is_at(parser, ._Delimiter_Opener_Bracket) {
                    brackets := start_node(parser)

                    parse_list_items(parser, ._Delimiter_Closer_Bracket, ._Unsettled_BracketListItem, ._ListItem)

                    _ = finish_node(parser, brackets, ._Unsettled_Brackets)
                }
                else if is_at(parser, ._Dot) { _ = parse_member_step(parser) }
                else { break }
            }

            finished = finish_node(parser, unsettled, ._Unsettled_Postfix)
        }
        else if is_at(parser, ._Delimiter_Opener_Paren) && shape == ._Value {
            call := start_parent_node(parser, finished)

            parse_list_items(parser, ._Delimiter_Closer_Paren, ._Argument, ._Argument)

            finished = finish_node(parser, call, ._Call)
            shape = ._Unsettled
        }
        else if is_at(parser, ._Delimiter_Opener_Bracket) && shape == ._Type {
            application := start_parent_node(parser, finished)

            parse_list_items(parser, ._Delimiter_Closer_Bracket, ._Argument, ._Argument, ._Infer)

            finished = finish_node(parser, application, ._TypeApplication)
        }
        else { break }
    }

    return
}
