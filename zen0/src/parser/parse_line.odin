package zen0__parser

import "../shared"

// Parses one line of a block (a declaration, an assignment, a compound assignment, a give, a break, a continue, a
// return or an expression)
//
// A line starting with `@mut`, or with a name followed by `:`, is a declaration
parse_line :: proc(parser: ^Parser) {
    if is_at(parser, ._Keyword_Give) {
        parse_give(parser)

        return
    }

    if is_at(parser, ._Keyword_Break) {
        parse_loop_exit(parser, ._Break)

        return
    }

    if is_at(parser, ._Keyword_Continue) {
        parse_loop_exit(parser, ._Continue)

        return
    }

    if is_at(parser, ._Keyword_Return) {
        parse_return(parser)

        return
    }

    is_name := is_at(parser, ._Identifier_Type) || is_at(parser, ._Identifier_Value)

    if is_at(parser, ._Keyword_Mut) || (is_name && peek(parser, 1) == ._Colon) {
        parse_declaration(parser, BLOCK_LINE_RECOVERY)

        return
    }

    target, _, is_intact := parse_expression(parser)

    if !is_intact {
        wrap_in_error_node_until(parser, BLOCK_LINE_RECOVERY)

        return
    }

    is_compound := get_next_significant_token_kind(parser) in COMPOUND_ASSIGNMENT_OPERATORS

    if !is_at(parser, ._Equals) && !is_compound { return }

    settle_blank(parser, target, ._Discard)

    assignment := start_parent_node(parser, target)

    consume_next_significant_token(parser)

    if _, _, value_is_intact := parse_expression(parser); !value_is_intact { wrap_in_error_node_until(parser, BLOCK_LINE_RECOVERY) }

    if is_compound { _ = finish_node(parser, assignment, ._Assignment_Compound) }
    else { _ = finish_node(parser, assignment, ._Assignment) }
}

// The operators that make a line a compound assignment (`target += value`)
@(private="file")
COMPOUND_ASSIGNMENT_OPERATORS :: bit_set[shared.TokenKind] {
    ._Plus_Equals, ._Plus_Percent_Equals, ._Plus_Pipe_Equals,
    ._Minus_Equals, ._Minus_Percent_Equals, ._Minus_Pipe_Equals,
    ._Star_Equals, ._Star_Percent_Equals, ._Star_Pipe_Equals,
    ._Star_Star_Equals, ._Star_Star_Percent_Equals, ._Star_Star_Pipe_Equals,
    ._Slash_Equals, ._Slash_Percent_Equals, ._Slash_Pipe_Equals,
    ._Slash_Slash_Equals, ._Slash_Slash_Percent_Equals, ._Slash_Slash_Pipe_Equals,
    ._Percent_Equals, ._Percent_Percent_Equals,
}
