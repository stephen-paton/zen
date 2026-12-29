package zen0__parser

// Parses a primary followed by any number of postfix steps (`.name`, `( items )` or `[ items ]`)
//
// A `(` after a value is a call (`f(x)`), and a `(` after a type is left for `parse_expression` (as the value of a
// construction)
//
// A `[` after a type applies it (`Slice[I32]`, itself a type), and a `[` after a value is left for whatever follows the
// expression
//
// A `(` or `[` after anything that may be either begins an `_Unsettled_Postfix`, which takes every postfix step after
// it without grouping them
parse_postfix :: proc(parser: ^Parser) -> (completed: CompletedMarker, shape: ExpressionShape, ok: bool) {
    completed, shape, ok = parse_primary(parser)

    if !ok { return }

    for {
        if at(parser, ._Dot) {
            access := precede(parser, completed)

            shape = parse_member_step(parser)

            completed = complete(parser, access, ._MemberAccess)
        }
        else if (at(parser, ._Paren_Open) || at(parser, ._Bracket_Open)) && shape == ._Unsettled {
            unsettled := precede(parser, completed)

            for {
                if at(parser, ._Paren_Open) {
                    parens := start(parser)

                    parse_items(parser, ._Paren_Close, PAREN_ITEM_RECOVERY, ._Unsettled_ParenItem)

                    _ = complete(parser, parens, ._Unsettled_Parens)
                }
                else if at(parser, ._Bracket_Open) {
                    brackets := start(parser)

                    parse_items(parser, ._Bracket_Close, BRACKET_ITEM_RECOVERY, ._Unsettled_BracketItem)

                    _ = complete(parser, brackets, ._Unsettled_Brackets)
                }
                else if at(parser, ._Dot) { _ = parse_member_step(parser) }
                else { break }
            }

            completed = complete(parser, unsettled, ._Unsettled_Postfix)
        }
        else if at(parser, ._Paren_Open) && shape == ._Value {
            call := precede(parser, completed)

            parse_items(parser, ._Paren_Close, PAREN_ITEM_RECOVERY, ._Argument)

            completed = complete(parser, call, ._Call)
            shape = ._Unsettled
        }
        else if at(parser, ._Bracket_Open) && shape == ._Type {
            application := precede(parser, completed)

            parse_items(parser, ._Bracket_Close, BRACKET_ITEM_RECOVERY, ._Argument, ._Infer)

            completed = complete(parser, application, ._TypeApplication)
        }
        else { break }
    }

    return
}
